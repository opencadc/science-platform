# CANFAR Science Platform Grafana dashboards

Eight dashboards for every CANFAR installation sharing one Grafana: a Home page with a
row per installation, sessions and their efficiency, cumulative usage, one user's usage
card, one session in detail, platform health with synthetic probes, the CANFAR control
plane, and the shared cluster underneath. Every panel reads one data source, Mimir.

Plain Grafana JSON in [`../grafana`](../grafana). Edit there, or edit in the Grafana UI
and export back over the file. The `canfar-dashboards` chart in [`../helm`](../helm) turns
each one into a ConfigMap that the Grafana sidecar collects, and pushes the recording rules
in [`../mimir`](../mimir) to the Mimir ruler.

| Dashboard | uid | Scope | Question it answers |
|---|---|---|---|
| **Home** | `canfar-home` | installation | Does a session start, is storage fast, is anything queued or failing — per installation? |
| **Sessions** | `canfar-sessions` | installation | Who is running what, what does each kind hold, and is it wasted? Community, project and efficiency rows are collapsed below. |
| **Usage** | `canfar-usage` | installation | Who consumed what over the last day, week, month or all time, and what does a typical session of each kind use? |
| **User** | `canfar-user` | installation | What has this one user held and used: CPU and memory with their efficiency, GPU-hours, network and local-disk bytes, the last 7 days, an hour-by-day heatmap of 30 days, monthly totals, and every session with its status and exit? Click a session to open it in Drilldown. |
| **Session Drilldown** | `canfar-drilldown` | installation | What exactly did this one session do? Click a Session ID for its logs from Skaha. |
| **Health** | `canfar-health` | installation | Are the probes passing, is anything queued, terminated, evicted or OOM-killed, and does every installation report? |
| **Platform Services** | `canfar-services` | installation | Is every workload in the system namespace up, what traffic reaches it, and what do Skaha and the Metrics API report? |
| **Cluster** | `canfar-cluster` | shared | Do we have room, is Kueue admitting, is any node in an OOM loop, and how do the nodes benchmark? |

233 panels across eight dashboards. Every dashboard links to Home, and Home's "Where
next" panel links to each of the others with the selected installations and time range.

The previous Overview, Communities & Projects, Efficiency & Waste, Platform Health,
Capacity, Queue & Scheduling and Storage dashboards (uids `canfar-overview`,
`canfar-communities`, `canfar-efficiency`, `canfar-platform-health`, `canfar-capacity`,
`canfar-queue`, `canfar-storage`) were folded into these. Their ConfigMaps disappear on
upgrade; delete any copy Grafana keeps by hand.

## Deploying

The `canfar-dashboards` chart installs on its own, or through the Skaha chart, which
imports it under the `grafanaDashboards` key (off by default). Either way, install it
**once** per Grafana. Dashboard uids are fixed strings and global to a Grafana
organisation, so two installs pointing at the same Grafana write ConfigMaps with the same
uids, and the sidecar imports whichever it wrote last. The `grafana_folder` annotation
files them differently but does **not** separate a uid.

The dashboards describe every installation sharing a Grafana, so one install carries an
`installations` map spanning them all. Where they share one cluster and one Grafana, their
metrics are already in one backend and differ only by namespace and OTLP job, so the
`$installation` picker spans them, rather than one install per environment.

The ConfigMaps go in the release namespace unless `namespace` names another; through the
Skaha chart they default to `canfar-dashboards`. That namespace must be one the Grafana
sidecar watches. If the sidecar is namespace-scoped (`SIDECAR_DASHBOARDS_NAMESPACE`, or
`sidecar.dashboards.searchNamespace` in the Grafana chart) and does not watch it, nobody
collects the ConfigMaps and **nothing reports an error**: the dashboards never appear.

`datasourceUid` must name a Prometheus-type data source that exists in the target
Grafana. See the note on the seeded data source under [Conventions](#conventions-worth-preserving-when-editing)
for why an unresolvable value fails silently rather than loudly.

### A dev set beside the live one

`dev: true` installs a second set that the live one never sees. The dashboards go in the
`CANFAR Science Platform Dev` folder with `-dev` on every uid, link and tag, and the rules
go in the `canfar-dev` Mimir rule namespace. `folder`, `uidSuffix` and `rules.namespace`
override any of the three. On keel-prod, from the repository root:

```bash
helm upgrade --install canfar-dashboards-dev dashboards/helm -n canfar-dashboards-dev \
  --create-namespace -f dashboards/helm/keel-prod-values.yaml --set dev=true
```

Edit, add or delete a JSON file under `grafana/` and run the same command again: Helm
updates, adds or removes the matching ConfigMap, and the rules Job re-syncs. `helm
uninstall canfar-dashboards-dev -n canfar-dashboards-dev` removes the dashboards and, in a
dev install only, runs a Job that deletes the `canfar-dev` rule namespace. A recorded
series does not carry its rule namespace, so the dev and live rules write the same series:
run one set of rules at a time.

## Installation identity

An installation is one Skaha release; its id is the release name (`canfar-skaha-prod`,
`src-skaha-staging`, …). All installations sharing a Grafana are listed once, on the
install that ships the dashboards ([`../helm/keel-prod-values.yaml`](../helm/keel-prod-values.yaml)
lists keel-prod's):

```yaml
installations:
  canfar-skaha-prod: {system: canfar-system-production, workloads: canfar-workloads,
                      skaha: "https://ws-uv.canfar.net/skaha/v1"}
  canfar-skaha-staging: {system: canfar-system-staging, workloads: canfar-staging-workloads,
                         skaha: "https://staging.canfar.net/skaha/v1"}
rules:
  enabled: true
  mimirAddress: http://mimir-distributed-gateway.monitoring.svc
```

`templates/rules.yaml` renders the map into one Mimir rule group recording
`canfar_installation_info{installation, role, namespace} 1`, one series per installation
and role (`system` is where Skaha and Metrics run, `workloads` where sessions run). A
post-install / Argo CD PostSync Job pushes it with `mimirtool rules sync --id=anonymous`,
because PrometheusRule is forbidden on keel-prod. sync deletes any group in its rule
namespace (`canfar`, or `canfar-dev` for a dev install) that it did not render, so one
install owns each rule namespace. The Job only talks to Mimir over HTTP: its ServiceAccount
has no Role and no mounted token. The render fails if two installations, or both roles of
one, claim the same namespace: they would show each other's sessions.

The identity reaches a query one of these ways, and every selector on an
installation-scoped dashboard uses one:

| Series | Scoped by | How |
|---|---|---|
| Scraped (kube-state-metrics, cAdvisor, kubelet, Kueue LocalQueue) | `namespace=~"$namespace"` or `"$system_namespace"` | hidden variables derived from `$installation` through `canfar_installation_info` |
| OTLP from the Metrics API | `"k8s.namespace.name"=~"$system_namespace"` | the service sets the resource attribute and the receiver promotes it to a label |
| OTLP from Skaha | `job=~"(.+/)?skaha-controller"` joined to `kube_pod_info{namespace=~"$system_namespace"}` | Skaha's series carry no namespace; `target_info`'s `host.name` is the pod name, so the join finds the namespace |
| Traefik (`traefik_service_*`) | `service=~"(${system_namespace:regex})-.+"` | Traefik names each backend `<namespace>-<service>-<port>@kubernetes` |
| Recorded per installation | `installation=~"$installation"` | the rule stamps the label |

`$installation` is multi-select with All; its `allValue` is unset, so All expands to the
listed ids rather than `.*`. The chart also fixes the Metrics `METRICS_OTEL__SERVICE_NAME`
(`skaha-metrics`) and `METRICS_OTEL__KUBERNETES_NAMESPACE` (the release namespace), and the
render fails if `metrics.env` or `deployment.skaha.extraEnv` still sets any of these.

The one dashboard tagged `shared`, Cluster, is cluster-wide instead: nodes, ClusterQueues
(which staging and prod share) and node disks belong to no single installation, and it
references no scope variable. Its "Coverage outside the map" row lists Metrics jobs and
session namespaces that no installation in the map claims; Health's Coverage table lists
map entries that report nothing.

`metrics/tests/test_dashboard_scope.py` fails CI on:

- a uid collision;
- an unscoped selector on a scoped dashboard, or a dashboard that is both scoped and shared;
- a probe series read without a range function;
- a variable a query uses but the dashboard does not define;
- a Home query using any variable other than `$installation` (its first row repeats per
  installation);
- a `canfar:*` series a dashboard reads that `mimir/rules.yaml` does not record.

## Recording rules

[`mimir/rules.yaml`](../mimir/rules.yaml) holds the static recording rules; the chart appends them to
the `canfar_installation_info` group in the same Mimir rule namespace, so one
`mimirtool rules sync` owns all of it. Every rule joins on the installation info series,
so every output carries `installation`.

| Group | Interval | Records |
|---|---|---|
| `canfar-sessions` | 1m | `canfar:session:info`, one series per running session pod with `session`, `user`, `kind`, `flavor`, `community`, `project`; per-pod CPU and memory requested, limit and used, and GPUs requested; `queue_wait_seconds` (Job start minus creation); `canfar:session:phase`, every session pod in any phase; `canfar:session:terminated`, why its container stopped (`reason`) |
| `canfar-rollups` | 1m | `canfar:kind:*` and `canfar:user:*` sums, including `canfar:user:gpu_requested`; `canfar:kind:idle_sessions` (under 0.05 cores averaged over an hour, still running); `canfar:installation:queued_sessions` and `oldest_queued_seconds` |
| `canfar-io` | 1m | per session pod and per user, in bytes per second (`:rate5m`): network received and sent on the pod's `eth0`, and local-disk read and written (/scratch and the container layer). /arc (CephFS) traffic runs over the node's network, not the pod's, so it is in neither |
| `canfar-daily`, `canfar-daily-memory` | 1h | per kind over a trailing day: pods, users, pods under 10% CPU, and P10, P25, P50, P75, P90 and max of each pod's own peak CPU and memory, requested and used |

Home, Sessions' trends, Usage, User and Health's queue-wait panel read these.
`canfar:session:phase` keeps finished and failed sessions visible after they leave
`canfar:session:info`, which only holds running pods. kube-state-metrics keeps an exit code
only for containers that restarted, so User shows the termination reason instead:
`Completed` is exit 0, `Error` a non-zero exit. Rollups start when
the rules are first synced, so anything reading them has no history before that, and how
far back they reach is the Mimir tenant's retention.

## Probes

perfpulse pushes one OTLP sample per run, with `job="<installation>/perfpulse"` and
`instance` set to the probe key (`spawn-notebook`, `spawn-headless`, `vospace-listing`,
`arc-copy`, `arc-usage`, `cpu-bench`, `disk-bench`). Every read goes through a range
function, because between runs there is no sample. Home shows the latest values; Health
has the Probes table (success over a day, last result and duration, and time since the
probe's CronJob last succeeded and last ran) and the probe trends; Cluster shows node
benchmarks. Freshness reads `kube_cronjob_status_*` joined on the CronJob's
`perfpulse.opencadc.org/probe` label, so a probe that stopped pushing still shows its age.

The remaining placeholders are substituted by `helm/templates/dashboards.yaml` at
render time:

| Placeholder | Substituted with |
|---|---|
| `__CANFAR_DS_UID__` | `datasourceUid` |
| `__CANFAR_SCRAPE_S__` | `scrapeIntervalSeconds` |

Substitution uses Helm's `replace`, **not `tpl`**. Grafana legend formats are written
`{{label}}`, and `tpl` would try to evaluate them as Helm template actions. The template
also fails the render if any `__CANFAR_*__` placeholder survives, because an
unsubstituted placeholder produces a dashboard that loads fine and shows nothing. Loading a
file straight into Grafana leaves them literal: render through Helm, or substitute by hand.

## Usage is cumulative, and deliberately has no time picker

Every other dashboard answers "what is happening now". **Usage** answers "who consumed
what over a period", which needs different mechanics, so it is a separate dashboard
rather than a mode of the Sessions efficiency rows. Its time picker is hidden; a
`$window` variable offers exactly four values (1 day, 1 week, 1 month, all time) and
every query uses `[$window]`.

Four properties are load-bearing:

- **Every panel is an instant query.** Nothing on this dashboard is a time series, so a
  range query would evaluate the same window at every step to render one number. Measured
  cost per panel on raw series: 0.3 s at one day, 1.9 s at the widest window.
- **CPU, memory and session-hours read the rollups; the rest are raw integrals.** The
  totals, by-user, by-kind, waste and efficiency panels are
  `sum_over_time(canfar:kind:*[$window]) / 60` (or `canfar:user:*`): one sample a minute,
  so each sample is a minute of that value. They cost a fraction of the raw join but only
  cover the time since the rules were deployed. GPU-hours, sessions launched and the
  community and ClusterQueue breakdowns have no rollup yet and stay on raw series as
  `sum_over_time(...) * $scrape / 3600` — a Riemann sum where a missing sample
  contributes zero, which is correct because the session did not exist then. `$scrape`
  is the scrape interval, exposed as a visible variable: set it wrong and every
  gauge-derived figure scales by exactly the wrong factor, so it must not be buried.
- **Labels are joined through the window, not instantaneously.** The join uses
  `max_over_time(kube_pod_labels[$window])`, because sessions that have ended no longer
  exist as an instant series. On one deployment that was the difference between 17 pods
  and about 2000 — a cumulative view built on the instant join would silently drop every
  finished session.
- **Headline totals carry the same session filter as the breakdowns.** They are checked
  to equal the sum of their parts; a total that does not reconcile with its own
  breakdown is worse than no total.

Two honest limits. **"All time" means as far back as the backend retains these series** —
on a deployment where the labels were only recently allowlisted, all time and one month
return the same figures. And **GPU-hours measure allocation, not utilisation**: a held
GPU may be idle, and real utilisation needs a DCGM exporter.

The Sessions efficiency rows keep only the live view. The cumulative "wasted" stats live
here, computed as requested minus used core-hours (and GiB-hours) from the rollups.

The **Session usage summary statistics** row answers the science team's question of what a
typical session of each kind uses: every pod of the last day is collapsed to its own peak,
then the table shows P10 to P90 and the max across pods, per kind, from the hourly
`canfar-daily` rules. It always describes the latest day, whatever `$window` says.

## Prerequisite: kube-state-metrics must expose the CANFAR labels

The session dashboards attribute usage by joining container metrics to `kube_pod_labels`.
kube-state-metrics drops object labels by default since v2.0, so the CANFAR keys must be
named in `--metric-labels-allowlist`. Today's contract needs at least:

```
pods=[canfar.net/id,canfar.net/username,canfar.net/name,canfar.net/kind,canfar.net/job,canfar.net/flavor,canfar.net/accelerator,canfar.net/community,canfar.net/project,canfar.net/app-id,kueue.x-k8s.io/cluster-queue-name,kueue.x-k8s.io/local-queue-name]
jobs=[<same list>]
cronjobs=[perfpulse.opencadc.org/probe]
```

Pods and jobs are separate allowlists in kube-state-metrics; the Sessions lifecycle and
duration panels and the queued-session rollups read Job labels, so both must be populated.
Health's probe freshness reads the CronJob label. Verify with three queries that should
each return a non-zero count:

```promql
count(kube_pod_labels{label_canfar_net_username!=""})
count(kube_job_labels{label_canfar_net_username!=""})
count(kube_pod_labels{label_kueue_x_k8s_io_cluster_queue_name!=""})
```

The last two Kueue keys are worth calling out because they are easy to mistake for a
mistake. They are **not** written by Skaha — `skaha/docs/labels.md` correctly lists only
`kueue.x-k8s.io/queue-name` and `kueue.x-k8s.io/priority-class`, and only on the Job.
`cluster-queue-name` and `local-queue-name` are added to the *pod* by Kueue itself at
admission, which is why the queue panels in the Sessions community rows can join them to
`kube_pod_labels`. Omit them from the allowlist and those five panels collapse to a single
unnamed bucket without erroring.

Cluster and Platform Services touch no CANFAR labels and do not depend on this, which
makes them a useful control: if those have data and the session dashboards do not, the
allowlist is the cause.

Other exporters required: **kube-state-metrics** (`kube_*`), **cAdvisor/kubelet**
(`container_*`, `kubelet_volume_stats_*`), **node-exporter** (`node_*`), and **Kueue**
metrics scraped into Prometheus (`kueue_*`). Only Cluster's Kueue rows and Health's
LocalQueue backlog need Kueue.

## Application metrics over OpenTelemetry

Platform Services opens with the system namespace's workloads (kube-state-metrics and
cAdvisor) and the traffic Traefik routes to them, which covers every service whether or not
it exports anything. Four rows then come from OpenTelemetry. Skaha is instrumented by the OpenTelemetry Java agent baked into its image; the
metrics service records its own instruments with the Python SDK and has no HTTP-framework
instrumentation, because a raw request path would put user and session names into labels.
Both push OTLP.

| Row | Kind | Collapsed |
|---|---|---|
| Skaha API | generic | no |
| Skaha JVM runtime | runtime, Java-only | **yes** |
| Metrics API | generic plus cache and sources | no |
| Metrics API cache internals | bespoke | **yes** |

**The generic row is a template, deliberately identical per service.** Adding a third
instrumented service means copying that row and changing two things: the service name in
the scope (the Metrics form when the service sets `k8s.namespace.name`, the Skaha join when
it does not) and the metric flavour. Panel titles repeat across rows on purpose — the row header is what
disambiguates them, and Grafana keys panels by id, not title.

| Panel | Expression shape |
|---|---|
| Replicas reporting | `count(target_info{…})` — the selector must name the service, since `target_info` is emitted by every OTLP service |
| Requests per second | `sum(rate({"<count metric>"}[$__rate_interval]))` |
| Server error ratio | 5xx over total, numerator `or vector(0)` so no-errors reads as 0%, denominator guarded `> 0` so no-traffic reads as No data |
| p95 | `histogram_quantile(0.95, …[$__range])` — whole range, since sparse traffic empties a short window |
| Requests by route | `sum by ("<route label>") (rate(…))`, stacked |
| Latency percentiles | p50 / p90 / p99 |
| Route breakdown | table: volume, p95, 5xx share, sortable — same 5xx basis as the headline stat, so a colour means the same thing in both |
| Outbound dependency | `http.client.*` p95 by peer |

The metrics service fills the generic row from its own request instrument rather than an
HTTP one: `canfar.metrics.compute.duration_seconds` split by `metrics.scope` (the four
surfaces) and `result.status`, with Redis command latency as its outbound dependency.
Health and readiness probes never reach that instrument, so nothing needs excluding.

Each service then gets its own row for the instruments it chooses to record — the
bespoke half. For the metrics service that is lookups by cache result, lease and fill
outcomes, the age of served snapshots, per-source latency, and per-replica readiness and
Redis health, none of which a generic agent could infer. A contract test,
`metrics/tests/test_dashboard_contract.py`, drives every instrument, derives the series and
labels the service exports, and fails CI when a dashboard queries anything else.

Two traps in that template, both learned the hard way:

- **The error-share fallback must carry labels.** `or vector(0)` produces a label-less
  vector, so dividing it by a per-route vector matches nothing and the column comes back
  empty for every route. The fallback is `total * 0` instead, which keeps the route label.
- **Do not clamp a ratio's denominator to 1.** It converts "nothing happened" into a real
  zero — a cache hit ratio of 0% reads as a cache that never hits. Guard with
  `/ (denominator > 0)` so the sample drops and the panel says No data. Clamping to `1`
  rather than an epsilon is worse still: it silently rewrites every denominator below one,
  so a disk doing 0.05 operations a second reported its latency multiplied by its rate.
- **`allValue` must not widen a matcher past the metric's own scope.** Where the metric
  name already identifies the subject the wildcard is harmless, but `target_info` is
  emitted by every instrumented service, so `allValue: ".*"` made both Replicas panels
  count every service on the cluster.
- **`avg_over_time` over a subquery averages the samples that exist, not the window.**
  Where the inner expression is ungrouped it produces no sample at all for an idle step, so
  a result later multiplied by `$__range_s` extrapolates a busy period across the whole
  range. Measured on one deployment: a 7-day window had samples for 1228 of 2016 steps and
  the waste figure was overstated by 64%. Put `or vector(0)` *inside* the subquery.
- **A stat whose window is `$__range` should set `"instant": true`.** Otherwise Grafana
  issues a range query and evaluates a full-range window at every step, to display one
  reduced number.

These rows are optional. Everything else on the dashboard works without them; if
telemetry is disabled or the OTLP endpoint is unreachable, these panels are empty and
nothing else changes.

Three properties of the pipeline shape how the queries are written.

**Metric names may keep their dots.** Where the receiver is configured with a
non-escaping translation strategy, a metric arrives as `jvm.memory.used_bytes`, not
`jvm_memory_used_bytes`, and every selector needs PromQL's UTF-8 quoting:

```promql
count({"jvm.memory.used_bytes"})
sum by ("http.route") (rate({"http.server.request.duration_seconds_count"}[$__rate_interval]))
```

Label names keep their dots too — `http.route`, `service.name`, `cache.result`. The
unquoted spelling is not an error, it simply matches nothing, so a panel written from
habit fails silently. If your receiver escapes to underscores instead, these panels need
the names rewritten.

**The two services describe requests differently.** The Java agent emits the stable HTTP
names (`http.server.request.duration_seconds`, label `http.route`, seconds), with routes
templated (`/skaha/v1/session/*`). The metrics service emits no HTTP metrics; its request
instrument is `canfar.metrics.compute.duration_seconds`, labelled by surface and outcome
but never by subject. No single query spans both, which is why the rows are separate.

**Instance identity is weak, and uneven between SDKs.** The Java agent sets
`service.instance.id` to a random UUID per JVM, so JVM panels cannot be joined to a pod
and a restart appears as a new instance; the per-replica panels are labelled by that id
because it is the only identity available. The metrics service sets
`service.instance.id` to its pod UID, so its replicas are counted correctly and each maps
to one pod. "Replicas reporting" counts reporting instances, which means a service whose
SDK omits the id reads 1 however many replicas it runs — stated in that panel's
description rather than hidden.

**A full request URL is not available on client metrics.** OpenTelemetry's HTTP client
metric convention deliberately omits it to bound cardinality: `url.full` exists only as a
span attribute, and traces are not exported here. Outbound panels therefore name a peer
as method plus `server.address:server.port`, which is as specific as the metric allows.
The metrics service's only outbound dependency on the request path is Redis, shown per
operation (`observe`, `publish`, `cooldown`, `release`, `ping`).

The service names are fixed by the chart (`skaha-controller`, `skaha-metrics`). The new
chart also prefixes them with the installation id as `service.namespace`, making `job`
`<installation>/<service>`; installations deployed before that export a bare `job`. The
selectors accept both forms, and scope by namespace instead, so either reports here.

A health probe can dominate request volume — on one deployment during development the
readiness probe was over 99.9% of all requests the metrics service saw. Skaha's rate and
latency panels exclude it explicitly and its by-route panels include it so its share stays
visible; the metrics service's request instrument never records probes.

## Label contract

These dashboards read the `canfar.net/*` session labels defined in
[`skaha/docs/labels.md`](../../skaha/docs/labels.md). kube-state-metrics rewrites label
keys before exposing them — characters outside `[a-zA-Z0-9_]` become `_`, camelCase
becomes snake_case, the result is lowercased, and `label_` is prefixed:

| Dimension | Kubernetes label | Prometheus label |
|---|---|---|
| Session ID | `canfar.net/id` | `label_canfar_net_id` |
| User | `canfar.net/username` | `label_canfar_net_username` |
| Session name | `canfar.net/name` | `label_canfar_net_name` |
| Session kind | `canfar.net/kind` | `label_canfar_net_kind` |
| Job | `canfar.net/job` | `label_canfar_net_job` |
| Flavor | `canfar.net/flavor` | `label_canfar_net_flavor` |
| Accelerator | `canfar.net/accelerator` | `label_canfar_net_accelerator` |
| Community | `canfar.net/community` | `label_canfar_net_community` |
| Project | `canfar.net/project` | `label_canfar_net_project` |
| Desktop app | `canfar.net/app-id` | `label_canfar_net_app_id` |

Three points from [CADC-15910](https://herzberg.atlassian.net/browse/CADC-15910) that
shape what is here:

- **`project` is the Kueue LocalQueue dimension and `community` the ClusterQueue /
  fair-share dimension.** The Sessions community rows group by both and show the Kueue
  queue labels beside them for that reason.
- **Both default to `default`, never missing.** Where attribution is not set at launch,
  every session carries `community=default` and `project=default`, and those panels
  collapse to a single bucket while the real segmentation sits in Kueue's own queue
  labels. A large `default` bucket means attribution is not being set, not that the
  dimension is unused — the panel descriptions say so.
- **GPU count is not a label.** Accelerator is only `gpu` or `none`; every GPU *count*
  on these dashboards comes from the `nvidia.com/gpu` resource request.

`canfar.net/cluster` and `canfar.net/site` are explicitly out of scope, which matches
the decision not to use a `cluster` label in joins.

Flavor changed shape, not just name. It used to be two boolean *Job* labels
(`opencadc.org/canfar-job-fixed|flexible`); it is now one pod-level value, so the
former Job-scoped sizing panel is a proper `fixed`/`flexible` breakdown that responds
to the session filters.

## Conventions worth preserving when editing

- **Session queries gate on `canfar.net/username`, not `canfar.net/id`.** Only labels
  in the kube-state-metrics allowlist exist as series. Both should be allowlisted, but the
  username gate is kept because it is the one every deployment allowlists first, and an
  earlier revision that gated on the session ID silently emptied every session panel.
  Drilldown groups by `pod` for the same reason — the pod name is always present and
  already encodes kind, user, and session ID.
- **One data source, no picker.** Every panel names the Mimir uid directly. The recording
  rules live only in Mimir, so a picker offering the plain Prometheus source (Grafana's
  default on keel-prod) could only show empty panels. Logs are not on these dashboards:
  Drilldown links each Session ID to `<skaha>/session/<id>?view=logs`, from the optional
  `skaha` URL of its installation, recorded as `skaha_url` on `canfar_installation_info`.
  Skaha asks for the viewer's own CANFAR login there.
- **Node names are shown as Kubernetes reports them.** An earlier revision ran them
  through `label_replace` to strip a common prefix and domain. Where that pattern does not
  match, `label_replace` leaves the target label unset and every row renders blank — a
  cosmetic saving bought with a silent failure. The full name also pastes straight into
  `kubectl`.
- **Rates use `$__rate_interval`**, never `$__interval` or a hard-coded `[5m]`.
- **Efficiency counts running pods only** — Pending and Completed pods hold no working
  set and would otherwise drag every efficiency number toward zero.
- **Windowed totals derive from `$__range_s`**, so "memory wasted" means what the time
  picker says.
- **Every panel carries a unit, a threshold, and a description** saying what to conclude
  from it rather than restating the title.

## Why Sessions, Health and Cluster are separate

Sessions answers "what is running, and is it wasted"; Health answers "is the platform
holding up for this installation"; Cluster answers the same for the hardware every
installation shares. Health deliberately carries no workload breakdown beyond what explains
a failure (kind, user, flavour), and Cluster carries nothing an installation could filter.

OOM appears in three places by design. Cluster owns the node view (which node, how often),
Health the session attribution (who was killed, which flavour), and Session Drilldown keeps
terminations because it is scoped to one chosen session and answers a different question:
did *this* session get killed. That is context, not duplication.

Health reads terminations from `kube_pod_container_status_terminated_reason`, the current
state, not `kube_pod_container_status_last_terminated_reason`: session Job pods never
restart, so the last-terminated state is never set on them.

Node-level kills come from `node_vmstat_oom_kill`, the kernel counter, joined to
`node_uname_info` for the node name since the metric only carries `instance`. They
are drawn as a single status-history grid: one cell per node per hour.

Buckets are pinned to an hour by setting the target's `interval` to `1h`, so a cell
means the same thing regardless of panel width or selected range. Colour runs
green-yellow-red by value on a scale pinned from 0 to 10; hover for the exact count.

The pin matters. A continuous scale maps the min and max of whatever data is on screen,
so a single very bad hour would rescale the panel and wash a moderately bad hour out to
green — and the meaning of a colour would shift between refreshes. Fixed bounds keep a
colour comparable across time and across nodes, at the cost of everything above 10
sharing the same red.

Cluster, Health and Home open at 24h; Sessions, Drilldown and Services at 6h. An hourly
grid needs enough columns to show a pattern, and six of them cannot.

The panel is read for shape rather than magnitude. On one deployment during development,
one node showed a single red hour of roughly 28 kills while another showed three separate
yellow hours of about 4 — one blew up once, the other is looping, and only the second
wants draining. A ranked list puts those two adjacent and says nothing about the
difference.

Three approaches were tried and dropped, recorded so they are not retried. Grids split
by node role with a vivid green zero state: almost the whole surface shouted and buried
the signal. A table built on the `timeSeriesTable` transformation with a Trend sparkline:
that transformation emits no separate numeric column, so it rendered as node names beside
grey squiggles with no counts. A sortable counts table beneath the grid: accurate, but
redundant once the grid became hourly and legible.

`container_oom_events_total` looks tempting because it carries `node` and `pod` directly.
Treat it as suspect and check it before relying on it: on one deployment its counters sat
flat at zero across a day in which `node_vmstat_oom_kill` recorded over a hundred kills.

## Storage: some volumes are not measurable

Health's Storage row has the Volume inventory and fill over time for the selected
installations' system and session namespaces. The inventory lists every
PersistentVolumeClaim from `kube_persistentvolumeclaim_info`, not only the ones with usage
metrics, because those can be very different sets. The kubelet only emits `kubelet_volume_stats_*` for volumes it can
stat through the CSI driver, so statically-provisioned volumes — CephFS in particular —
are commonly absent. On one deployment during development a small minority of claims
reported usage, covering well under a quarter of provisioned capacity.

Capacity therefore comes from the claim (always present) and Used and Fill from kubelet
(often absent), with unmeasurable volumes showing "not measurable" rather than being
dropped.

There are no storage totals. Summing claims counted one CephFS's statfs once per claim
that mounts it, which read 43.9 PiB used against 1.93 PiB of projects. Totals for /arc
come from the `arc-usage` probe instead (`arc_usage_*` on Home and Health), which reads
CephFS's own recursive counters from inside a session.

## Known gaps

- **No multi-cluster selectors.** Whether a `cluster` label exists depends on the
  backend: where Prometheus remote-writes to a long-term store, the store's copy is
  usually stamped with one while Prometheus's own is not. These dashboards join on
  neither, so they work against either — but it also means they cannot separate two
  clusters sharing one store. Scoping is by installation, through namespace and OTLP job.
- **Rollups cover kind and user only.** The
  [CANFAR Metrics Collection](https://herzberg.atlassian.net/wiki/spaces/C/pages/2335047722/CANFAR+Metrics+Collection)
  page specifies a `canfar:id:*` to `canfar:user:*` to `canfar:project:*` to
  `canfar:community:*` chain with tiered retention. [`mimir/rules.yaml`](../mimir/rules.yaml) records the
  session, kind and user levels; project, community and GPU rollups are unwritten, so
  those Usage panels still read raw series. Retention is a Mimir tenant setting.
- **Ephemeral (local) storage usage is not measurable.** Requests and limits are exposed
  by kube-state-metrics, node capacity by node-exporter, and admitted totals by Kueue
  where the ClusterQueue covers `ephemeral-storage` — but how much a session has actually
  written is not in Prometheus at all. It lives in the kubelet Summary API
  (`/stats/summary` → `pods[].ephemeral-storage.usedBytes`), which is JSON and needs a
  translator to scrape. The *consequence* is visible:
  `kubelet_evictions{signal="ephemeralstorage.available"}` and the `DiskPressure` node
  condition.
- **Percentile and waste panels are expensive** — they use
  `max_over_time(...[$__range:5m])` subqueries. Fine at 24h; be careful over a month.
- **Metrics nothing emits yet** are not charted: login latency, token issuance success
  rate, group membership query latency, and authentication uptime. A panel that can never
  populate is indistinguishable from a broken one. Skaha's *own* API latency and
  throughput are no longer in this list — they arrive over OpenTelemetry and are charted
  on Platform Services.
- **Session counts come from `kube_job_*`.** Skaha launches every session as a Job, which
  makes lifecycle and wall-clock duration directly readable, but bounds those counts by
  the Job TTL controller's retention.
