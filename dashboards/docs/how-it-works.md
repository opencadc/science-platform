# How the metrics reach a panel

This page explains how a measurement travels from the cluster to a Grafana panel, why the
pipeline has this shape, and where it loses data. For the full list of series, see
[Metrics the dashboards read](metrics.md).

## One store, many installations

keel-prod runs four CANFAR installations: canfar prod and staging, and SRC prod and
staging. All four share one Prometheus, one Mimir and one Grafana. So the dashboards are
not installed once per installation. One install of the `canfar-dashboards` chart serves
all four, and the `$installation` picker selects among them.

The measurements come from three kinds of writer:

```mermaid
flowchart LR
  E[Exporters: kube-state-metrics, cAdvisor, kubelet, node-exporter, Kueue, Traefik] -->|scrape| P[Prometheus]
  O[Skaha and the Metrics API] -->|OTLP push| P
  F[perfpulse probes] -->|OTLP push| P
  P -->|remote write| M[Mimir]
  M --> R[Mimir ruler] -->|canfar:* series| M
  M --> G[Grafana]
```

- **Exporters** describe what Kubernetes holds: Pods, Jobs, containers, nodes and queues.
  Prometheus scrapes them every 15 seconds.
- **Services** describe their own requests. Skaha and the Metrics API push OpenTelemetry
  metrics to Prometheus's OTLP receiver.
- **Probes** describe what a user gets. perfpulse launches a session, copies files to
  `/arc` and times the storage API, then pushes one sample per run.

The Mimir ruler then joins and sums the raw series into `canfar:*` series every minute or
every hour. Grafana reads only Mimir. It reads Mimir rather than Prometheus because the
recording rules exist only in Mimir, and a panel that reads Prometheus for a recorded
series shows nothing.

## Every query is scoped by installation

Nothing in a raw series says which installation it belongs to. A session Pod has a
namespace, and only the `installations` map in the chart values knows that
`canfar-workloads` belongs to `canfar-skaha-prod`. The chart turns that map into
`canfar_installation_info`, one series per installation and role. Each dashboard derives
hidden `$namespace` and `$system_namespace` variables from it, and each recording rule
joins on it to stamp `installation` on its output.

The OTLP services carry the identity themselves. The Skaha chart sets the
`service.namespace` resource attribute to the installation id, and Prometheus stores it in
`job`, as in `canfar-skaha-prod/skaha-controller`. perfpulse does the same with
`job="<installation>/perfpulse"`.

| Series | Scoped by |
|---|---|
| Scraped (kube-state-metrics, cAdvisor, kubelet, Kueue LocalQueue) | `namespace=~"$namespace"` or `namespace=~"$system_namespace"` |
| OTLP from the Metrics API | `"k8s.namespace.name"=~"$system_namespace"` |
| OTLP from Skaha | `job=~"(.+/)?skaha-controller"`, joined through `target_info`'s `host.name` to `kube_pod_info{namespace=~"$system_namespace"}` |
| Traefik | `service=~"(${system_namespace:regex})-.+"`, because Traefik names each backend `<namespace>-<service>-<port>@kubernetes` |
| Recorded | `installation=~"$installation"` |
| perfpulse | `job=~"${installation:regex}/perfpulse"` |

Cluster is the one dashboard that is not scoped. Nodes and ClusterQueues belong to no
single installation, because staging and prod share them.

`metrics/tests/test_dashboard_scope.py` fails CI when a selector on a scoped dashboard
has no scope. An unscoped selector is the easiest mistake to make, and the hardest to see.
The panel looks right and silently counts all four installations.

## Why panels read rollups, not raw series

A session's usage and its identity live in different series. CPU and memory come from
cAdvisor's `container_*` series. The user, kind, community and project come from
`kube_pod_labels`. A panel that shows "CPU by community" has to join the two on
`namespace` and `pod`. Run in a panel, that join reads every container series in the
workloads namespace and every Pod-label series, on every load, for every viewer, at every
step of a time series. Over a 30-day window it reads 30 days of both. On keel-prod that
is the most expensive thing Grafana can ask Mimir to do.

So the join runs once, in the Mimir ruler, and panels read its output. The rules work in
three tiers. Each tier reads only the tier above it:

```mermaid
flowchart LR
  R[Raw series: container_*, kube_pod_*] -->|join on Pod, every minute| S[canfar:session:*<br>one series per running session Pod]
  S -->|sum by a dimension, every minute| A[canfar:kind:*, canfar:user:*,<br>canfar:community:*, canfar:cluster_queue:*]
  S -->|each Pod's peak over a day, every hour| D[canfar:kind:*:pod_max_1d]
```

1. **Session series** (`canfar:session:*`) do the join. Each one is a running session Pod
   with its identity already on it as labels: `installation`, `user`, `kind`, `flavor`,
   `community`, `project`, `accelerator`, `cluster_queue`, `local_queue` and `session`.
   There are as many as there are running sessions, a few hundred, not one per container.
   A panel that needs one session or one user filters these by label and joins nothing.
2. **Aggregates** (`canfar:kind:*`, `canfar:user:*`, `canfar:community:*`,
   `canfar:cluster_queue:*`, `canfar:installation:*`) sum the session series by one
   dimension. There are a handful of series per installation. A total over a month reads
   one series per kind or per community, not one per Pod.
3. **Daily summaries** (`canfar:kind:*:pod_max_1d`, `canfar:kind:pods:1d`) run hourly over
   the trailing day. They hold the per-kind percentiles that would otherwise be a
   subquery over every Pod.

Home, Sessions, Usage and User read only these series. CI fails if any of them reads
`kube_pod_labels` or a `container_*` series. Drilldown, Health, Services and Cluster still
read raw series, because they look at one Pod, one node or one system workload. A selector
on that one thing keeps the read small.

The rollups are plain Mimir series, so a custom dashboard can read them too. Anyone can
query a `canfar:*` series in Grafana Explore by name.

The Metrics API, which feeds the Science Portal, does not read these rollups, on purpose.
Not every deployment runs Mimir or this chart. The Metrics API talks to each metrics
backend through its own adapter and returns one fixed shape, so it cannot depend on rules
that only this chart installs. It caches its own answers in Redis instead. [Metrics the dashboards
read](metrics.md#rollups-you-can-query) lists each one with its source and how often it
is recorded.

Rollups have two costs. A rollup has no history before its rule is first synced, so a new
rollup shows an empty window until that much time has passed. And a rollup records only
the dimensions it sums by. To slice by a new dimension, add a label to
`canfar:session:info` or a new aggregate. Do not join raw series in a panel.

## A session as the dashboards see it

Skaha launches every session as a Kubernetes Job. Kueue holds the Job suspended until the
session's ClusterQueue has room, then lets the Job create its Pod. The chart below shows
the stages that the metrics can tell apart. It comes from a TLA+ model that TLC checked.

```mermaid
---
title: "A session as the dashboards see it"
---
stateDiagram-v2
  s0: Queued in Kueue
  s1: Deleted
  s2: Pod starting
  s3: Running
  s4: Failed
  s5: Finished
  [*] --> s0
  s0 --> s1: the user deletes the session
  s0 --> s2: Kueue admits the Job
  s2 --> s1: the user deletes the session
  s2 --> s3: the container starts
  s3 --> s1: the user deletes the session
  s3 --> s4: the container exits non-zero or is OOM-killed
  s3 --> s5: the container exits 0
  s4 --> s1: the Job TTL removes it
  s5 --> s1: the Job TTL removes it
```

Each stage shows up in different recorded series:

| Stage | Recorded in |
|---|---|
| Queued in Kueue | `canfar:installation:queued_sessions` and `canfar:installation:oldest_queued_seconds` count the Job. No Pod exists yet, so no `canfar:session:*` series exists. |
| Pod starting | `canfar:session:phase{phase="Pending"}` |
| Running | `canfar:session:info` and every per-session usage series, `canfar:session:queue_wait_seconds`, and `canfar:session:phase{phase="Running"}` |
| Finished | `canfar:session:phase{phase="Succeeded"}` and `canfar:session:terminated{reason="Completed"}` |
| Failed | `canfar:session:phase{phase="Failed"}` and `canfar:session:terminated{reason="Error"}` or `{reason="OOMKilled"}` |
| Deleted | nothing new. The series stop, and Mimir keeps their history. |

`canfar:session:info` holds Running Pods only. A Pending Pod holds no working set, and a
finished Pod uses nothing, so counting either would pull every efficiency number toward
zero. User and Drilldown read `canfar:session:phase` and `canfar:session:terminated`
instead, so finished and failed sessions stay visible there.

The Job TTL is `ttlSecondsAfterFinished` in `helm/skaha-config/launch-*.yaml`. By default
it is one hour for headless sessions and one day for the other kinds. Until the TTL passes, a finished Pod stays in Kubernetes, and the
rules keep recording its phase.

The model checks five rules. Four hold:

- `canfar:session:info` never includes a queued session.
- A session is never in both `canfar:session:info` and the queued count.
- `canfar:session:terminated` appears only after the container stops.
- `canfar:session:queue_wait_seconds` appears only after the Pod runs.

The fifth rule breaks: **a session Pod that is deleted before the next rule evaluation
leaves no recorded trace.** The ruler evaluates once a minute. If a user deletes a session
seconds after Kueue admits it, `canfar:session:phase` never sees the Pod. The raw
`kube_pod_*` series may still catch it, because Prometheus scrapes every 15 seconds. Usage
loses nothing that matters here: a Pod that lived under a minute used under a minute of
anything.

## A probe run

perfpulse runs each probe as its own CronJob with `concurrencyPolicy: Forbid`, so two runs
of one probe never overlap. One process runs the probe function once, in a forked child,
and pushes one sample. A session probe does more: it launches a headless session through
Skaha as a user would, runs the function inside it, and reads the result back from the
session log. The session cannot reach Prometheus, so the CronJob pod pushes.

```mermaid
---
title: "One run of a session probe"
---
stateDiagram-v2
  s0: Run starts
  s1: Leftovers deleted
  s2: Pushing the result
  s3: Session queued or running
  s4: Reported failure
  s5: Nothing reported
  s6: Deleting the session
  s7: Reading the session log
  s8: Reported success
  [*] --> s0
  s0 --> s1: the probe deletes sessions earlier runs left
  s1 --> s2: Skaha refuses the session
  s1 --> s3: Skaha accepts the session
  s2 --> s4: Prometheus accepts the push
  s2 --> s5: Prometheus rejects the push
  s3 --> s6: the timeout passes or the session fails
  s3 --> s5: the probe pod is killed
  s3 --> s7: the session completes
  s4 --> s0: the CronJob fires again
  s5 --> s0: the CronJob fires again
  s6 --> s2: the probe deletes the session
  s6 --> s5: the probe pod is killed
  s7 --> s6: the timeout passes or the probe reads the log
  s7 --> s5: the probe pod is killed
  s2 --> s8: Prometheus accepts the push
  s8 --> s0: the CronJob fires again
```

Every session a probe launches has the fixed name `perfpulse-<probe key>`. The probe
deletes it in a `finally` block, whatever happened. When that delete fails, or the child is
killed 20 seconds past the timeout before it can delete, the session is left behind. The
next run deletes every session with that name before it creates its own. That is the
first arrow in the chart, and `session_launch_swept_sessions` counts what it found.

The model checks four rules. Three hold:

- At most one probe session exists at any time, counting leftovers.
- A run reports success only when its session completed and its log held the inner
  probe's success line.
- No session of this run is still running when the run ends.

The fourth rule breaks: **not every run reports a result.** Two paths end in "Nothing
reported". The probe pod can be killed by the kernel or by node loss, and then no code runs
to push. Or Prometheus can reject the push. Health therefore does not trust the probe's own
series alone. Its Probes table also reads `kube_cronjob_status_last_schedule_time` and
`kube_cronjob_status_last_successful_time`, which kube-state-metrics reports whether or not
the probe pushed. A probe that stopped reporting still shows its age.

A run that fails still pushes `perfpulse_probe_success 0` and its duration. It pushes none
of the function's own series. A failure therefore shows as a gap in a timing chart and a
red cell in the Probes table, never as a timing of zero.

Between two runs there is no sample at all. Every panel reads a probe series through a
range function, such as `last_over_time(perfpulse_probe_success[1h])`. The window must be
longer than the probe's schedule, or the panel shows nothing between runs.

## Why storage usage and claim sizes disagree

Health's **Volume inventory** shows each volume's capacity, the bytes used, and the fill.
On keel-prod the claim sizes are wrong, and the table deliberately does not trust them.

The CANFAR volumes are static CephFS volumes. Each PersistentVolume points at a fixed
directory in Ceph, and each claim's size, typically `1000Gi` or `1Ti`, is a number the
operator typed. Ceph does not enforce it. The kubelet's `kubelet_volume_stats_*` series
come from statfs on the mounted directory. That reports the directory's Ceph quota, or the
whole filesystem when the directory has none. So a 1 TiB claim can report 1.9 PiB used.

Several claims also mount the same Ceph directory. canfar prod and staging cavern mount
one path, so they report the same usage, and a sum counts that usage twice. An older
version of the panel summed the claims and showed 5.74 PiB used against about 1.9 PiB of
real data.

The table therefore takes capacity from `kubelet_volume_stats_capacity_bytes` and falls
back to the claim's size only when the kubelet reports nothing. It has no total. For the
size of `/arc` itself, read the `arc-usage` probe, which asks CephFS for its own recursive
counters from inside the session namespace.

## Why Usage has no time picker

Every other dashboard answers "what is happening now?" Usage answers "who consumed what
over a period?" That needs different queries, so Usage hides the time picker and offers a
`$window` of one day, one week, one month, or all time.

- Each panel is an instant query. A range query would evaluate the whole window at every
  step to draw one number.
- CPU, memory and session-hours read the one-minute rollups:
  `sum_over_time(canfar:kind:cpu_used_cores[$window]) / 60`. Each sample is one minute
  of that value. The rollups start when the rules were first synced, so they have no
  history before that.
- GPU-hours, sessions launched and the community and ClusterQueue breakdowns have no
  rollup yet. They read raw series as `sum_over_time(...) * $scrape / 3600`. `$scrape` is a
  visible variable on purpose: if it is wrong, every one of those figures is off by the
  same factor.
- The label join uses `max_over_time(kube_pod_labels[$window])`. An instant join would
  drop every session that has ended. On one deployment that was 17 Pods instead of about
  2000.
- "All time" means as far back as Mimir keeps the series.
- GPU-hours measure allocation, not use. Use needs a DCGM exporter, which keel-prod does not
  run.

The **Session usage summary statistics** table always describes the last day, whatever
`$window` says. It reads the hourly `canfar-daily` rules.

## Why Sessions, Health and Cluster are separate

Sessions answers "what is running, and is it wasted?" Health answers "is this installation
holding up?" Cluster answers the same for the hardware that every installation shares.
Health carries a workload breakdown only where it explains a failure: kind, user, or
flavor. Cluster carries nothing that an installation could filter.

OOM kills appear in three places, and each answers a different question. Cluster shows
which node kills, and how often, from the kernel counter `node_vmstat_oom_kill`. Health
shows which sessions were killed. Drilldown shows whether this one session was killed.

Cluster draws node OOM kills as a grid with one cell per node per hour, coloured on a fixed
scale from 0 to 10. A scale that followed the data would let one bad hour wash every other
hour out to green. The grid is read for shape. One node with a single red hour blew up
once. Another with three yellow hours is looping, and that is the node to drain.

`container_oom_events_total` looks easier, because it carries `node` and `pod`. On
keel-prod it stayed at zero through a day in which `node_vmstat_oom_kill` counted more than
a hundred kills. Check it before you rely on it.

## Why the OTLP queries look different

Skaha and the Metrics API describe requests in different ways, so Platform Services gives
each its own rows.

- Prometheus keeps the dots in OTLP names. A query must quote them:
  `sum by ("http.route") (rate({"http.server.request.duration_seconds_count"}[$__rate_interval]))`.
  The unquoted spelling is not an error. It matches nothing.
- The Java agent in Skaha emits the stable HTTP metrics with templated routes such as
  `/skaha/v1/session/*`. The Metrics API emits no HTTP metrics, because a raw path would
  put user and session names into labels. Its request metric is
  `canfar.metrics.compute.duration_seconds`, labelled by surface and outcome.
- The Java agent sets `service.instance.id` to a random UUID per JVM, so a restart looks
  like a new instance and JVM panels cannot be joined to a Pod. The Metrics API sets it to
  its Pod UID.
- Client metrics carry no URL. OpenTelemetry leaves `url.full` to spans to bound
  cardinality, and no traces are exported here. An outbound panel names a peer by
  `server.address` and port.
- A readiness probe can be almost all of a service's requests. Skaha's rate and latency
  panels exclude `/skaha/availability`. The Metrics API never records probes.

`metrics/tests/test_dashboard_contract.py` drives every Metrics API instrument and fails CI
when a dashboard queries a series or label that the service does not export.

## What the dashboards cannot show

- **Local disk use per session.** Requests and limits are in kube-state-metrics, but bytes
  written to `/scratch` exist only in the kubelet Summary API, which is JSON. Only the
  consequence is visible: `kubelet_evictions{signal="ephemeralstorage.available"}` and the
  `DiskPressure` node condition.
- **`/arc` traffic per session.** CephFS traffic runs over the node's network, not the
  Pod's `eth0`.
- **GPU use.** Only GPU requests are measured.
- **Rollups above the user.** Project, community and GPU rollups are not written, so those
  Usage panels read raw series. How far back a rollup reaches is the Mimir tenant's
  retention.
- **Sessions older than the Job TTL in raw series.** Session counts on Sessions come from
  `kube_job_*`, so they reach back only as far as the Job TTL. Recorded series keep the
  history.
- **Login latency, token issuance, group lookups and authentication uptime.** Nothing emits
  them yet. A panel that can never fill is indistinguishable from a broken one, so none is
  drawn.

## Regenerate the charts

The two charts come from TLA+ models in [`models/`](models). The `statechart` command in
the pstack plugin checks a model with TLC and writes the chart. It needs Java and
`tla2tools.jar` 1.7.4.

```bash
cd dashboards/docs/models
TLA2TOOLS=/path/to/tla2tools.jar statechart Session.tla --config Session.cfg --view session-view.ts --out /tmp/session-chart
TLA2TOOLS=/path/to/tla2tools.jar statechart Probe.tla --config Probe.cfg --view probe-view.ts --out /tmp/probe-chart
```

The models leave out several things. The session model has no image pull failure that
keeps a Pod Pending, no eviction, and no Kueue preemption. The probe model has no
CronJob-level `activeDeadlineSeconds`, and it treats every failed delete alike.
