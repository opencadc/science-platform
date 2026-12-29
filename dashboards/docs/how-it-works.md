# How the metrics reach a panel

This page explains how a measurement travels from the cluster to a Grafana panel, why the
pipeline has this shape, and where it loses data. For the full list of series, see
[Metrics the dashboards read](metrics.md).

## One store, many installations

keel-prod runs four CANFAR installations. They are CANFAR prod, CANFAR staging, SRC prod and
SRC staging. All four share one Prometheus, one Mimir and one Grafana. So you do not install
the dashboards once per installation. One install of the `dashboards` chart serves all four,
and the `$installation` picker selects among them.

The measurements come from three kinds of source:

```mermaid
flowchart LR
  E[Exporters: kube-state-metrics, cAdvisor, kubelet, node-exporter, DCGM, Kueue, Traefik] -->|scrape| P[Prometheus]
  O[Skaha and the Metrics API] -->|OTLP push| P
  F[perfpulse probes] -->|OTLP push| P
  P -->|remote write| M[Mimir]
  M --> R[Mimir ruler] -->|canfar:* series| M
  M --> G[Grafana]
```

The diagram shows keel-prod. On a cluster without Mimir, Prometheus runs the rules and Grafana
reads Prometheus. The dashboards work the same way.

- **Exporters** report on Pods, Jobs, containers, nodes, GPUs and queues. On keel-prod,
  Prometheus scrapes the container and GPU series every 15 seconds and the others in this
  list every 30 seconds.
- **Services** report on their own requests. Skaha and the Metrics API push OpenTelemetry
  metrics to Prometheus's OTLP receiver.
- **Probes** measure what a user gets. perfpulse launches a session, copies files to
  `/arc` and times the storage API, then pushes one sample per run.

The ruler then calculates the `canfar:*` series from the raw series, every minute or
every hour. Panels read the store that runs the rules, because the `canfar:*` series exist only
there. On keel-prod that is Mimir, because CANFAR may not create a PrometheusRule there. The
two log panels on Session Drilldown are the exception. They read Loki.

## Every query is scoped by installation

Nothing in a raw series says which installation it belongs to. A session Pod has a
namespace, and only the `installations` map in the chart values says that
`canfar-workloads` belongs to `canfar-skaha-prod`. The chart turns that map into
`canfar_installation_info`, one series per installation and role. From that series, a
dashboard that scopes raw series by namespace derives the hidden variables that it needs,
`$namespace`, `$system_namespace` or both. Each recording rule uses the series to add the
`installation` label to its output.

The OTLP services carry the identity themselves. The Skaha chart sets the
`service.namespace` resource attribute to the installation id. Prometheus stores the id in
`job`, as in `canfar-skaha-prod/skaha-controller`. perfpulse does the same with
`job="<installation>/perfpulse"`.

| Series | Scoped by |
|---|---|
| Scraped (kube-state-metrics, cAdvisor, kubelet, Kueue LocalQueue) | `namespace=~"$namespace"` or `namespace=~"$system_namespace"` |
| OTLP from the Metrics API | `"k8s.namespace.name"=~"$system_namespace"` |
| OTLP from Skaha | `job=~"(.+/)?skaha-controller"`, joined through `target_info`'s `host.name` to `kube_pod_info{namespace=~"$system_namespace"}` |
| Traefik | `service=~"(${system_namespace:regex})-.+"`, because Traefik names each backend `<namespace>-<service>-<port>@kubernetes` |
| Recorded | `installation=~"$installation"` |
| Session logs in Loki | `namespace=~"$namespace"` and `pod=~"$pod"` |
| perfpulse | `job=~"${installation:regex}/perfpulse"` |

Cluster is the one dashboard that is not scoped. Nodes and ClusterQueues belong to no
single installation, because staging and prod share them.

`metrics/tests/test_dashboard_scope.py` fails CI when a selector on a scoped dashboard
has no scope. Without the test this mistake is hard to notice, because the panel looks right
while it counts all four installations.

## Why panels read rollups, not raw series

A session's usage and its identity are in different series. CPU and memory come from
cAdvisor's `container_*` series. The user, kind, community and project come from
`kube_pod_labels`. A panel that shows "CPU by community" has to join the two on
`namespace` and `pod`. In a panel, that join reads every container series and every Pod-label
series in the workloads namespace. It reads them again on every load, for every viewer. Over
a 30-day window it reads 30 days of both.

So the join runs once a minute in the Mimir ruler, and panels read its output. The outputs
are called rollups:

```mermaid
flowchart LR
  P["Container, GPU and Pod series"] -->|add the session labels, every minute| S["Session series<br>canfar:session:*"]
  J["Job series"] -->|record what just happened, every minute| E["Session events<br>canfar:job:*, canfar:session:oom_killed"]
  P -->|record new OOM kills, every minute| E
  S -->|add up by one label, every minute| T["Totals<br>canfar:kind:*, canfar:user:* and others"]
  J -->|count what is queued, every minute| T
  S -->|summarize the last day, every hour| D["Daily summaries<br>canfar:kind:*:1d, canfar:kind:*:pod_max_1d"]
```

1. **Session series** do the join. Each running session Pod gets one series for each
   measurement. The series already has the user, the kind, the community and the other
   session labels. keel-prod has a few hundred running sessions, so each measurement has a
   few hundred series. A panel that needs one session or one user filters by label and
   joins nothing.
2. **Session events** record that a session was created, completed, failed or OOM-killed.
   Kubernetes deletes a finished Job after an hour or a day. A panel that counts the Jobs
   that exist now misses most of a week. The events stay in Mimir after the Job is gone.
3. **Totals** add up the session series by one label, such as kind or user. Core-hours by
   kind over a month reads one series per kind instead of one per Pod. The totals of queued
   sessions count Jobs, because a queued session has no Pod yet.
4. **Daily summaries** run every hour over the last 24 hours. They hold the percentiles of
   each kind. Without them, a panel would reread a day of every Pod's samples.

A few choices in the rules affect the numbers that you see:

- CPU use is a rate over 5 minutes, and GPU use is an average over 5 minutes. A burst of a
  few seconds shows up smaller than it was.
- Memory use is the working set at that minute, not an average.
- Only running Pods count. [A session as the dashboards see
  it](#a-session-as-the-dashboards-see-it) explains why.
- GPU efficiency divides by the GPUs that the exporter measured, not by the GPUs that
  sessions requested. A minute without exporter data is then left out instead of counted as
  idle.

Usage and User read nothing but rollups. Home and Sessions read rollups for everything about
session use. Home also reads the probes, their CronJobs and Skaha's request count. Sessions
also reads the state of the Jobs that exist now. CI fails if any of these four reads
`kube_pod_labels` or a `container_*` series.

Drilldown reads the session series for its charts and `kube_pod_labels` for its pickers and
its inventory. Health reads rollups and raw series, because some of its panels look at one
Pod. Services reads raw series, because system workloads have no session labels. Cluster
reads the node rules that the monitoring stack already records.

You can read the rollups too. [Rollups you can query](metrics.md#rollups-you-can-query) lists
each one with its source, its calculation and how often it runs.

The Metrics API, which feeds the Science Portal, does not read the rollups. Some deployments
run neither Mimir nor this chart, and the Metrics API has to work there. It reads each
metrics backend through its own adapter and caches the answers in Redis.

Rollups have two limits. A rollup has no history from before its rule was first synced, so a
panel that reads a new one starts empty. A rollup also keeps only the labels that its rule
names. To split a number by a new label, add the label to `canfar:session:info` or add a new
total. Do not join raw series in a panel.

## A session as the dashboards see it

Skaha launches every session as a Kubernetes Job. Kueue holds the Job suspended until the
session's ClusterQueue has room, then lets the Job create its Pod. With Skaha 1.7.0 and
earlier, a session that has no queue in the chart values does not wait in Kueue. The chart
below shows the stages that the metrics can tell apart. It comes from a TLA+ model that TLC
checked.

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
| Any stage, when it happens | `canfar:job:created`, `canfar:job:completed_seconds`, `canfar:job:failed` and `canfar:session:oom_killed`, each for 5 minutes |
| Deleted | nothing new. The series stop, and Mimir keeps their history. |

`canfar:session:info` holds Running Pods only. A Pending Pod holds no working set, and a
finished Pod uses nothing, so counting either would pull every efficiency number toward
zero. User reads `canfar:session:phase` and `canfar:session:terminated` instead, so finished
and failed sessions stay visible there.

The Job TTL is `ttlSecondsAfterFinished` in `helm/skaha-config/launch-*.yaml`. By default
it is one hour for headless sessions and one day for the other kinds. Until the TTL passes, a
finished Pod stays in Kubernetes, and the rules keep recording its phase.

The model checks five rules. Four hold:

- `canfar:session:info` never includes a queued session.
- A session is never in both `canfar:session:info` and the queued count.
- `canfar:session:terminated` appears only after the container stops.
- `canfar:session:queue_wait_seconds` appears only after the Pod runs.

The fifth rule breaks: **a session Pod that is deleted before the next rule evaluation has
no `canfar:session:*` series.** The ruler evaluates once a minute. If a user deletes a
session seconds after Kueue admits it, `canfar:session:phase` never records the Pod. The use
of that Pod is missing from the totals, but it ran for less than a minute. `canfar:job:created`
still counts the session itself, because it looks back two minutes for Jobs that Prometheus
scraped.

## A probe run

perfpulse runs each probe as its own CronJob with `concurrencyPolicy: Forbid`, so two runs
of one probe never overlap. One process runs the probe function once, in a forked child,
and pushes one sample. A session probe does more. It launches a headless session through
Skaha, as a user would, and runs the function inside that session. It then reads the result
from the session log. The session cannot reach Prometheus, so the CronJob pod pushes.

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
- When a run ends, the probe has deleted its session or the session counts as a leftover.

The fourth rule breaks: **not every run reports a result.** Two paths end in "Nothing
reported". The kernel can kill the probe pod, or the pod can lose its node, and then no code
runs to push. Or Prometheus can reject the push. Home therefore does not rely only on the
probe's own series. Its Probes table also reads `kube_cronjob_status_last_schedule_time` and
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
On keel-prod the claim sizes are wrong, and the table does not use them when the kubelet
reports a size.

The CANFAR volumes are static CephFS volumes. Each PersistentVolume points at a fixed
directory in Ceph, and each claim's size, typically `1000Gi` or `1Ti`, is a number the
operator typed. Ceph does not enforce it. The kubelet's `kubelet_volume_stats_*` series
come from statfs on the mounted directory. That reports the directory's Ceph quota, or the
whole filesystem when the directory has none. So a 1 TiB claim can report 1.9 PiB used.

Several claims also mount the same Ceph directory. Cavern in CANFAR prod and Cavern in CANFAR
staging mount one path, so both report the same usage. A sum counts that usage twice. An older
version of the panel summed the claims and showed 5.74 PiB used against about 1.9 PiB of
real data.

The table therefore takes capacity from `kubelet_volume_stats_capacity_bytes` and falls
back to the claim's size only when the kubelet reports nothing. It has no total. For the
size of `/arc` itself, read the `arc-usage` probe, which asks CephFS for its own recursive
counters from inside the session namespace.

## Why Usage has no time picker

Every other dashboard answers "what is happening now?" Usage answers "who consumed what
over a period?" That needs different queries. Usage therefore hides the time picker and has
a `$window` picker with one day, one week, one month and all time.

- Each panel is an instant query. A range query would evaluate the whole window at every
  step to draw one number.
- CPU, memory, GPU and session-hours read the one-minute rollups:
  `sum_over_time(canfar:kind:cpu_used_cores[$window]) / 60`. Each sample is one minute
  of that value.
- "All time" looks back 365 days. It finds less when Mimir keeps less, or when the rule is
  newer than that.
- GPU-hours held count the GPUs that sessions requested. GPU-hours used count how much of
  that time the GPUs were busy, as NVIDIA's exporter reports it. GPU efficiency divides the
  GPU-hours used by the GPU-hours that the exporter measured.

The **Session usage summary statistics** table always covers the last day, even when
`$window` is longer. It reads the hourly `canfar-daily` rules.

## Why Sessions, Health and Cluster are separate

Sessions answers "what is running, and is it wasted?" Health answers "is this installation
working?" Cluster answers "is the shared hardware working?"
Health splits a number by kind, user or flavor only where the split explains a failure.
Cluster shows nothing that the installation picker could filter.

OOM kills appear in three places, and each answers a different question. Cluster shows
which node kills, and how often, from the kernel counter `node_vmstat_oom_kill`. Health
shows which users, kinds and flavors lost sessions. User shows which of one user's sessions
were killed.

Cluster draws node OOM kills as a grid with one cell per node per hour, coloured on a fixed
scale from 0 to 10. If the scale followed the data, one hour with thousands of kills would
turn every other hour green. Look for repeats. A node with one red hour had one incident. A node
with three yellow hours in a row keeps killing processes, so drain that one.

`container_oom_events_total` looks like a better source, because it has `node` and `pod`. On
keel-prod it stayed at zero through a day in which `node_vmstat_oom_kill` counted more than
a hundred kills. Check it before you rely on it.

## Why the OTLP queries look different

Skaha and the Metrics API describe requests in different ways, so Platform Services gives
each its own rows.

- The dashboards write OTLP names with dots, so a query must quote them:
  `sum by ("http.route") (rate({"http.server.request.duration_seconds_count"}[$__rate_interval]))`.
  The unquoted spelling is not an error. It matches nothing. By default, Prometheus replaces
  the dots with underscores, so the chart rewrites the names in every query unless
  `utf8MetricNames` is on.
- The Java agent in Skaha emits the stable HTTP metrics with templated routes such as
  `/skaha/v1/session/*`. The Metrics API emits no HTTP metrics, because a raw path would
  put user and session names into labels. Its request metric is
  `canfar.metrics.compute.duration_seconds`, labelled by `metrics.scope` and `result.status`.
- The Java agent sets `service.instance.id` to a random UUID per JVM, so a restart looks
  like a new instance. The id does not name a Pod, so the JVM panels join each series to its
  Pod through `target_info`'s `host.name`. The Metrics API sets `service.instance.id` to its
  Pod UID.
- Client metrics carry no URL. OpenTelemetry leaves `url.full` to spans to bound
  cardinality, and neither service exports traces. An outbound panel names a peer by
  `server.address` and port.
- A readiness probe can be almost all of a service's requests. Skaha's rate and latency
  panels exclude `/skaha/availability`. The Metrics API never records probes.

`metrics/tests/test_dashboard_contract.py` drives every Metrics API instrument and fails CI
when a dashboard queries a series or label that the service does not export.

## What the dashboards cannot show

- **Local disk use per session.** Requests and limits are in kube-state-metrics. Bytes
  stored in `/scratch` exist only in the kubelet Summary API, which Prometheus does not
  scrape. When a disk fills up, Health shows the evicted session Pods and Cluster
  shows the nodes with the `DiskPressure` condition.
- **`/arc` traffic per session.** CephFS traffic runs over the node's network, not the
  Pod's `eth0`.
- **How well a busy GPU is used.** A GPU counts as busy whenever its compute engine is
  working. The job may use only a small part of the chip.
- **Anything older than the rollup.** A rollup reaches back as far as the Mimir tenant's
  retention, and never before its rule was first synced.
- **Login latency, token issuance, group lookups and authentication uptime.** Nothing emits
  them yet. An empty panel looks the same as a broken one, so the dashboards have no panel
  for these.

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
