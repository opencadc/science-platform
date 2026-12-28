# Metrics the dashboards read

This page lists every series that the CANFAR dashboards read. It says where each series comes
from, what labels it has, and which dashboard reads it. For why the pipeline has this shape, see
[How the metrics reach a panel](how-it-works.md). For the sources that you must install, see
[What your cluster needs](requirements.md).

Every series comes from one Grafana data source, Prometheus or Mimir. `datasourceUid` sets its
uid, and the default is `prometheus`. Session logs are not a series. The two log panels on
Session Drilldown read them from Loki, and `lokiDatasourceUid` sets that uid.

## Sources

| Source | Writes | Collected by | Scope |
|---|---|---|---|
| kube-state-metrics | `kube_*` | Prometheus scrape | every namespace |
| cAdvisor in the kubelet | `container_*` | Prometheus scrape | every Pod |
| kubelet | `kubelet_volume_stats_*` | Prometheus scrape | volumes the kubelet can stat |
| node-exporter | `node_*` | Prometheus scrape | every node |
| Kueue controller | `kueue_*` | Prometheus scrape | ClusterQueues and LocalQueues |
| Traefik | `traefik_service_*` | Prometheus scrape | every routed backend |
| NVIDIA DCGM exporter | `DCGM_FI_*` | Prometheus scrape | every GPU |
| Skaha (OpenTelemetry Java agent) | `http.*`, `jvm.*`, `target_info` | OTLP push to Prometheus | one per Skaha replica |
| Metrics API (OpenTelemetry Python SDK) | `canfar.metrics.*`, `target_info` | OTLP push to Prometheus | one per Metrics replica |
| perfpulse | `perfpulse_probe_*` and `<function>_<key>` | OTLP push to Prometheus | one sample per probe run |
| Prometheus, running the rules of the monitoring stack | `cluster:*`, `instance:*`, `namespace_cpu:*`, `namespace_memory:*` | recording rules that this chart does not own, listed in [Recording rules of the monitoring stack](#recording-rules-of-the-monitoring-stack) | the cluster, a node or a namespace |
| the ruler of Prometheus or Mimir | `canfar_installation_info`, `canfar:*` | recording rules in this chart, listed in [Rollups you can query](#rollups-you-can-query) | per installation |

Prometheus on keel-prod remote-writes everything to Mimir, which stamps
`cluster="keel-prod"`. No dashboard selects on `cluster`.

## Installation identity

The chart records one series per installation and role from the `installations` map in
its values.

| Series | Labels | Value |
|---|---|---|
| `canfar_installation_info` | `installation` (Skaha release name), `role` (`system` or `workloads`), `namespace`, `skaha_url` (optional) | `1` |

`role="system"` is the namespace where Skaha and the Metrics API run. `role="workloads"`
is the namespace where sessions run. Every recording rule reads this series, directly or
through another rollup, so every `canfar:*` series carries `installation`.

## Session labels

Skaha writes `canfar.net/*` labels on each session Job and Pod
([`skaha/docs/labels.md`](../../skaha/docs/labels.md)). kube-state-metrics exposes them on
`kube_pod_labels` and `kube_job_labels`. It replaces each character outside
`[a-zA-Z0-9_]` with `_`, lowercases the key, and adds the `label_` prefix.

| Dimension | Kubernetes label | Prometheus label | Recorded as |
|---|---|---|---|
| Session ID | `canfar.net/id` | `label_canfar_net_id` | `session` |
| User | `canfar.net/username` | `label_canfar_net_username` | `user` |
| Session name | `canfar.net/name` | `label_canfar_net_name` | not recorded |
| Session kind | `canfar.net/kind` | `label_canfar_net_kind` | `kind` |
| Job | `canfar.net/job` | `label_canfar_net_job` | not recorded |
| Flavor | `canfar.net/flavor` | `label_canfar_net_flavor` | `flavor` |
| Accelerator | `canfar.net/accelerator` | `label_canfar_net_accelerator` | `accelerator` |
| Community | `canfar.net/community` | `label_canfar_net_community` | `community` |
| Project | `canfar.net/project` | `label_canfar_net_project` | `project` |
| Desktop app | `canfar.net/app-id` | `label_canfar_net_app_id` | not recorded |
| ClusterQueue | `kueue.x-k8s.io/cluster-queue-name` (Pod, set by Kueue) | `label_kueue_x_k8s_io_cluster_queue_name` | `cluster_queue` |
| LocalQueue | `kueue.x-k8s.io/local-queue-name` (Pod, set by Kueue) | `label_kueue_x_k8s_io_local_queue_name` | `local_queue` |

kube-state-metrics exposes a label only when `--metric-labels-allowlist` names it. The
allowlist needs these entries:

```text
pods=[canfar.net/id,canfar.net/username,canfar.net/name,canfar.net/kind,canfar.net/job,canfar.net/flavor,canfar.net/accelerator,canfar.net/community,canfar.net/project,canfar.net/app-id,kueue.x-k8s.io/cluster-queue-name,kueue.x-k8s.io/local-queue-name]
jobs=[<the same list>]
```

On keel-prod the allowlist exposes every Pod and Job label. It exposes no CronJob label.

A session is any Pod or Job with a non-empty `label_canfar_net_username`. The GPU count is
the `nvidia_com_gpu` resource request, not a label. `canfar.net/accelerator` is only `gpu`
or `none`.

The Skaha version decides the queue and the `community` label:

| Skaha | LocalQueue | ClusterQueue | `community` |
|---|---|---|---|
| 1.7.0 and earlier | the one that the chart values set for the session kind or for `default`, if any | the one that the LocalQueue points to | always `default` |
| later | one for each user, named `<user>-<community>-lq` | the one of the default community | the name of the default community in the chart values |

An installation that upgrades can have series with both community names. [About per-user LocalQueue
routing](../../docs/design/local-queue-job-routing.md) explains the later versions.

Skaha sets `project` to `default` for every session, and `project` does not affect the queue.
The dashboards do not read `canfar.net/cluster` or `canfar.net/site`.

## Scraped series

The table lists each scraped series that a dashboard or a recording rule reads. "Rules"
means [`../mimir/rules.yaml`](../mimir/rules.yaml). Usage and User read no scraped series.

| Series | What it measures | Read by |
|---|---|---|
| `kube_pod_labels` | session identity, joined to usage | Drilldown, Health, Cluster, rules |
| `kube_pod_info` | Pod to node and to Skaha host | Drilldown, Services, Cluster |
| `kube_pod_status_phase` | Pod phase. Usage counts Running Pods only. | Health, Services, Cluster, rules |
| `kube_pod_status_reason` | eviction | Health |
| `kube_pod_created`, `kube_pod_status_scheduled_time` | how long a Pod waited for a node | rules |
| `kube_pod_status_ready` | readiness of system Pods | Services |
| `kube_pod_owner` | the Job that created a Pod | rules |
| `kube_pod_container_resource_requests` | CPU, memory, GPUs and ephemeral storage asked for | Health, Services, Cluster, rules |
| `kube_pod_container_resource_limits` | CPU and memory ceilings | Services, rules |
| `kube_pod_container_status_terminated_reason` | why a container stopped now | rules |
| `kube_pod_container_status_last_terminated_reason`, `kube_pod_container_status_last_terminated_timestamp` | why and when a restarted container stopped | rules |
| `kube_pod_container_status_restarts_total` | restarts | Health, Services |
| `kube_pod_container_status_waiting_reason` | `CrashLoopBackOff`, `ImagePullBackOff` | Services |
| `kube_pod_container_info` | image per container | Services |
| `kube_job_created`, `kube_job_status_start_time` | queue wait, queued sessions | rules |
| `kube_job_status_active`, `kube_job_status_succeeded` | state of the Jobs that exist now | Sessions |
| `kube_job_status_failed` | failed Jobs, with the reason | Sessions, rules |
| `kube_job_status_completion_time` | when a Job completed | rules |
| `kube_job_labels` | session identity of a Job | Sessions, rules |
| `kube_cronjob_status_last_schedule_time`, `kube_cronjob_status_last_successful_time` | when a probe last ran and last succeeded | Home |
| `kube_deployment_*`, `kube_statefulset_*`, `kube_horizontalpodautoscaler_*` | replicas of system workloads | Services |
| `kube_node_info` | node names for the node picker | Cluster |
| `kube_node_status_allocatable`, `kube_node_status_condition`, `kube_node_spec_unschedulable` | node room and health | Cluster |
| `kube_persistentvolumeclaim_resource_requests_storage_bytes` | claim size, the fallback capacity | Health |
| `container_cpu_usage_seconds_total` | CPU used | Services, rules |
| `container_memory_working_set_bytes` | memory used | Services, rules |
| `container_network_receive_bytes_total`, `container_network_transmit_bytes_total` | Pod `eth0` traffic | rules |
| `container_fs_reads_bytes_total`, `container_fs_writes_bytes_total` | local-disk traffic: `/scratch` and the container layer | rules |
| `kubelet_volume_stats_capacity_bytes`, `kubelet_volume_stats_used_bytes` | statfs of a mounted volume | Health |
| `kubelet_running_pods` | Pods running on a node | Cluster |
| `node_memory_MemTotal_bytes`, `node_memory_MemAvailable_bytes` | node memory, the operating system included | Cluster |
| `node_uname_info` | node-exporter address to node name | Cluster |
| `node_vmstat_oom_kill` | kernel OOM kills per node | Cluster |
| `node_disk_*` | throughput and latency of physical disks | Cluster |
| `DCGM_FI_PROF_GR_ENGINE_ACTIVE` | share of time a GPU's compute engine was working | Cluster, rules |
| `DCGM_FI_DEV_FB_USED`, `DCGM_FI_DEV_FB_FREE` | GPU memory used and free, in MiB | Cluster, rules |
| `kueue_pending_workloads`, `kueue_admitted_active_workloads`, `kueue_admission_*`, `kueue_evicted_workloads_total` | ClusterQueue backlog and admission | Cluster |
| `kueue_cluster_queue_nominal_quota`, `kueue_cluster_queue_resource_usage` | ClusterQueue quota and use | Cluster |
| `kueue_local_queue_pending_workloads`, `kueue_local_queue_admitted_active_workloads`, `kueue_local_queue_reserving_active_workloads` | LocalQueue backlog | Health |
| `kueue_local_queue_evicted_workloads_total` | sessions that Kueue stopped to make room for others | Health |
| `traefik_service_requests_total`, `traefik_service_request_duration_seconds_bucket` | traffic to each system backend | Services |

## Recording rules of the monitoring stack

Cluster reads these rules instead of adding up every Pod. They come with the
kube-prometheus-stack, not with this chart. If your cluster does not run them, the panels that
read them go blank.

| Series | Value |
|---|---|
| `cluster:node_cpu:sum_rate5m` | cores in use on all nodes |
| `:node_memory_MemAvailable_bytes:sum` | memory still available on all nodes |
| `instance:node_cpu_utilisation:rate5m`, `instance:node_memory_utilisation:ratio` | share of one node's CPU or memory in use. `instance` is the node-exporter address. |
| `instance:node_num_cpu:sum` | CPUs of one node |
| `namespace_cpu:kube_pod_container_resource_requests:sum`, `namespace_cpu:kube_pod_container_resource_limits:sum`, and the same for `namespace_memory` | requests and limits of Pending and Running Pods, by namespace |
| `cluster:namespace:pod_cpu:active:kube_pod_container_resource_requests`, `cluster:namespace:pod_memory:active:kube_pod_container_resource_requests` | requests of Pending and Running Pods, by container, with `node` |

Use measured on a node includes the operating system and the system daemons, so CPU reads
slightly higher than the sum of its Pods. Memory can read lower than that sum, because a
Pod's working set includes file cache that the kernel can take back.

## OpenTelemetry series

Skaha and the Metrics API push OTLP to Prometheus's OTLP receiver. This page writes the names
with dots, as in `{"jvm.memory.used_bytes"}`. A Prometheus with default settings stores that
series as `jvm_memory_used_bytes`. `utf8MetricNames` selects the form that the dashboards query.

| Service | `job` | Series | Read by |
|---|---|---|---|
| Skaha | `<installation>/skaha-controller` | `http.server.request.duration_seconds_*` (labels `http.route`, `http.response.status_code`), `http.client.request.duration_seconds_bucket`, `jvm.memory.*`, `jvm.gc.duration_seconds_*`, `jvm.thread.count`, `jvm.cpu.time_seconds_total`, `target_info` | Services. Home reads the request count, and Health reads `target_info`. |
| Metrics API | `<installation>/skaha-metrics` | `canfar.metrics.compute.duration_seconds_*` (labels `metrics.scope`, `result.status`), `canfar.metrics.cache.lookups_total` (`cache.result`), `canfar.metrics.cache.leases_total` (`lease.outcome`), `canfar.metrics.cache.fill.duration_seconds_count`, `canfar.metrics.cache.age_seconds_bucket`, `canfar.metrics.provider.duration_seconds_bucket`, `canfar.metrics.provider.errors_total` (`provider.name`), `canfar.metrics.redis.duration_seconds_*` (`db.operation.name`), `canfar.metrics.redis.health`, `canfar.metrics.readiness`, `target_info` | Services. Cluster reads readiness, and Health reads `target_info`. |

The Skaha chart sets `service.namespace` to the installation id, so `job` is
`<installation>/<service>`. Installations on a Skaha chart older than 1.11.0 export only
`<service>`. Services reads both forms. Home and Health read only the first form, because the
second does not name the installation. For an older installation, **API 5xx** on Home shows
"not measured".

## Probe series

perfpulse runs each probe as a Kubernetes CronJob and pushes one OTLP sample per run. A
probe is a Python function decorated with `@perfpulse`. Each key `k` that the function
returns becomes the gauge `<function>_<k>`. Every run also pushes two series of its own.

| Series | Value |
|---|---|
| `perfpulse_probe_success` | `1` when the function returned valid values, `0` when it raised, timed out, crashed or returned something invalid |
| `perfpulse_probe_duration_seconds` | seconds the run took, in both cases |

A failed run pushes only those two series. Every probe series carries
`job="<installation>/perfpulse"` and `instance="<probe key>"`, the key under `probes:` in
the perfpulse chart values. perfpulse writes no `target_info`.

A probe runs in one of three places:

| Placement | Values | Runs in | Measures what a user gets from |
|---|---|---|---|
| CronJob | default | the perfpulse release namespace | the public APIs |
| Workload | `workload: true` | the installation's session namespace, admitted by Kueue, with `/arc` mounted | a session node |
| Session | `session: {cores, ram}` | a headless session that the CronJob launches through Skaha | the whole launch path |

These probes ship with perfpulse:

| Function | Placement on keel-prod | Key on keel-prod | Series |
|---|---|---|---|
| `perfpulse.probes.skaha:session_launch` | session, every 30 minutes | `session-launch` | `session_launch_start_seconds` (create call to process start), `session_launch_create_seconds` (create call to session id), `session_launch_done_seconds` (create call to `Completed`), `session_launch_swept_sessions` (leftovers deleted first) |
| `perfpulse.probes.storage:vospace_listing` | CronJob, at :01 and :31 | `vospace-listing` | `vospace_listing_home_seconds`, `vospace_listing_projects_seconds` |
| `perfpulse.probes.storage:arc_scratch_copy` | workload, at :07 and :37 | `arc-copy` | `arc_scratch_copy_small_to_arc_seconds`, `_large_to_arc_seconds`, `_small_to_scratch_seconds`, `_large_to_scratch_seconds` (100 files of 1 KB, one file of 1 GB, each fsynced) |
| `perfpulse.probes.storage:arc_usage` | workload, at :23 | `arc-usage` | `arc_usage_capacity_bytes`, `arc_usage_used_bytes`, `arc_usage_used_ratio` (statvfs of `/arc`), `arc_usage_home_bytes`, `arc_usage_home_files`, `arc_usage_projects_bytes`, `arc_usage_projects_files` (CephFS `ceph.dir.rbytes` and `ceph.dir.rfiles`) |
| `perfpulse.probes.node:cpu_benchmark` | workload, at :13 and :43 | `cpu` | `cpu_benchmark_sha256_bytes_per_second` |
| `perfpulse.probes.node:disk_benchmark` | workload, at :19 and :49 | `disk` | `disk_benchmark_write_bytes_per_second`, `disk_benchmark_read_bytes_per_second` |
| `perfpulse.probes.swarp:swarp_coadd` | not installed | none | `swarp_coadd_input_bytes`, `_stage_seconds`, `_split_seconds`, `_coadd_seconds` |

A session probe adds `create_seconds`, `done_seconds` and `swept_sessions` to any function
that runs in a session. If `arc_usage` ran as a session probe, it would also push
`arc_usage_create_seconds`. The keel-prod schedule is the hand-installed `perfpulse`
release in `canfar-perfpulse`.

Home draws every probe series in this section except `session_launch_swept_sessions` and the
`swarp_coadd` series. It reads each one through a range function such as
`last_over_time(...[1h])`, because no sample exists between two runs. Health reads
`perfpulse_probe_success` too, for its Coverage table.

Home matches a CronJob to its probe by name, because the perfpulse chart names each CronJob
`<release>-<probe key>`. The release name must be `perfpulse` or end in `-perfpulse`, and the
CronJob must be in a namespace of the `installations` map. Otherwise the probe has no
schedule age in the Probes table.

## Rollups you can query

A rollup is a series that Prometheus or Mimir calculates from other series and stores under a
new name. The rules are in [`../mimir/rules.yaml`](../mimir/rules.yaml). Every rollup in
this section starts with `canfar:` and carries the `installation` label. Query one by name
in Grafana, in Explore or in your own dashboard, with the data source that the dashboards
read. Always filter on `installation`:

```promql
sum by (kind) (canfar:kind:cpu_used_cores{installation="canfar-skaha-prod"})
```

[Why panels read rollups, not raw series](how-it-works.md#why-panels-read-rollups-not-raw-series)
gives the reasons for this design.

There are four kinds of rollup:

| Kind | Rule groups | One series per | Every | Use it for |
|---|---|---|---|---|
| Session series | `canfar-sessions`, `canfar-io`, `canfar-gpu` | running session Pod | 1 minute | one session, or a label that no total keeps |
| Session events | `canfar-events` | Job or Pod, for 5 minutes after the event | 1 minute | how many sessions were created, completed, failed or OOM-killed |
| Totals | `canfar-rollups`, `canfar-rollups-queue`, `canfar-io`, `canfar-gpu` | kind, user, community, ClusterQueue or installation | 1 minute | use over a period |
| Daily summaries | `canfar-daily`, `canfar-daily-memory` | kind, or kind and quantile | 1 hour | the typical session of each kind |

The tables below have these columns:

- **Query this** is the metric name to use in Grafana.
- **Source** is the series that the rule reads.
- **Calculation** is what the rule does to the source.
- **Every** is how often the ruler runs the rule. Each run writes one sample.

A rollup has no samples from before its rule was first synced. If your window starts
earlier, the query covers only the part after that.

The chart loads all groups as one PrometheusRule, or into one Mimir rule namespace. That
namespace is `canfar`, or `canfar-dev` for a dev install. The chart adds one more group,
`canfar-installations`, which records `canfar_installation_info` from the chart values.
Rules in one group run in order, so a rule can read the output of an earlier one in the same
run.

By default, the Mimir ruler allows 20 rules in a group. That limit is why CPU and memory have
separate daily groups. It is also why the chart refuses more than 10 installations when it
loads the rules into Mimir, because each installation needs two rules.

To count the rules, run this command from the repository root:

```bash
grep -c 'record:' dashboards/mimir/rules.yaml
```

### Session series: group `canfar-sessions`

Each rule except the last two writes one series per running session Pod. The series carries
these 12 labels, called the session labels in the tables:

`installation`, `namespace`, `pod`, `session`, `user`, `kind`, `flavor`, `community`,
`project`, `accelerator`, `cluster_queue`, `local_queue`

`canfar:session:info` holds the labels and has the value 1. Most of the other rules sum a
raw series over the Pod's containers and then multiply the sum by `canfar:session:info`. The
multiplication leaves the number unchanged, adds the session labels, and drops every Pod that
is not a running session. The tables call this step "add the session labels".

| Query this | Source | Calculation | Every | Value |
|---|---|---|---|---|
| `canfar:session:info` | `kube_pod_labels`, `kube_pod_status_phase{phase="Running"}`, `canfar_installation_info` | rename `label_canfar_net_*` and `label_kueue_*` to the session labels, keep Running Pods | 1m | `1` |
| `canfar:session:cpu_requested_cores` | `kube_pod_container_resource_requests{resource="cpu"}` | sum per Pod, add the session labels | 1m | cores |
| `canfar:session:cpu_limit_cores` | `kube_pod_container_resource_limits{resource="cpu"}` | sum per Pod, add the session labels | 1m | cores |
| `canfar:session:cpu_used_cores` | `container_cpu_usage_seconds_total` | `rate[5m]`, sum per Pod, add the session labels | 1m | cores |
| `canfar:session:memory_requested_bytes` | `kube_pod_container_resource_requests{resource="memory"}` | sum per Pod, add the session labels | 1m | bytes |
| `canfar:session:memory_limit_bytes` | `kube_pod_container_resource_limits{resource="memory"}` | sum per Pod, add the session labels | 1m | bytes |
| `canfar:session:memory_used_bytes` | `container_memory_working_set_bytes` | sum per Pod, add the session labels | 1m | bytes, working set |
| `canfar:session:gpu_requested` | `kube_pod_container_resource_requests{resource="nvidia_com_gpu"}` | sum per Pod, add the session labels | 1m | GPUs |
| `canfar:session:queue_wait_seconds` | `kube_job_status_start_time`, `kube_job_created`, `kube_pod_owner`, `kube_pod_status_scheduled_time`, `kube_pod_created` | The wait in Kueue (Job start minus Job creation) plus the wait for a node (Pod scheduled minus Pod created), add the session labels | 1m | seconds |
| `canfar:session:phase` | `kube_pod_labels`, `kube_pod_status_phase` | one series per session Pod in any phase. Labels: `installation`, `namespace`, `pod`, `session`, `user`, `kind`, `flavor`, `phase` | 1m | `1` |
| `canfar:session:terminated` | `kube_pod_container_status_terminated_reason`, `canfar:session:phase` | one series per session Pod and stop reason. Labels: `installation`, `namespace`, `pod`, `session`, `user`, `kind`, `reason` | 1m | `1` |

`reason` is `Completed` for exit code 0, `Error` for any other exit code, or `OOMKilled`.
Kubernetes can report other reasons, and the rule keeps them as they are.

The last two rules also cover Pods that are not running, so a finished or failed session
stays visible until Kubernetes deletes its Pod.

### Session events: group `canfar-events`

Kubernetes deletes a finished Job after an hour or a day. A panel that counts the Jobs that
exist now misses the rest. These rules record each event when it happens, as one series per
Job or Pod that lasts 5 minutes. The Job series carry `installation`, `namespace`,
`job_name`, `session`, `user`, `kind`, `flavor`, `community`, `project` and `accelerator`.

| Query this | Source | Calculation | Every | Value |
|---|---|---|---|---|
| `canfar:job:info` | `kube_job_labels`, `canfar_installation_info` | every session Job seen in the last 2 minutes | 1m | `1` |
| `canfar:job:created` | `kube_job_created`, `canfar:job:info` | Jobs created in the last 5 minutes | 1m | `1` |
| `canfar:job:completed_seconds` | `kube_job_status_completion_time`, `kube_job_created`, `canfar:job:info` | Jobs completed in the last 5 minutes | 1m | seconds from creation to completion, queue wait included |
| `canfar:job:failed` | `kube_job_status_failed`, `canfar:job:info` | Jobs that failed for good in the last 5 minutes, with `reason` | 1m | `1` |
| `canfar:session:oom_killed` | `kube_pod_container_status_terminated_reason`, `kube_pod_container_status_last_terminated_reason`, `kube_pod_container_status_last_terminated_timestamp`, `canfar:session:phase` | session Pods OOM-killed in the last 5 minutes, also when the container restarted. Labels: `installation`, `namespace`, `pod`, `session`, `user`, `kind`, `flavor` | 1m | `1` |

`reason` on `canfar:job:failed` is `BackoffLimitExceeded` when the session failed, or
`DeadlineExceeded` when it reached its time limit.

To count events in a window, count the series, not the samples:

```promql
count by (kind) (max_over_time(canfar:job:created{installation="canfar-skaha-prod"}[7d]))
```

The count includes events from up to 5 minutes before the window starts.

### Session traffic: group `canfar-io`

| Query this | Source | Calculation | Every | Value |
|---|---|---|---|---|
| `canfar:session:network_receive_bytes:rate5m`, `canfar:session:network_transmit_bytes:rate5m` | `container_network_*_bytes_total{interface="eth0"}` | `rate[5m]`, sum per Pod, add the session labels | 1m | bytes per second |
| `canfar:session:disk_read_bytes:rate5m`, `canfar:session:disk_write_bytes:rate5m` | `container_fs_*_bytes_total` | `rate[5m]`, sum per Pod, add the session labels | 1m | bytes per second, on the node's local disk |
| `canfar:user:network_receive_bytes:rate5m`, `canfar:user:network_transmit_bytes:rate5m`, `canfar:user:disk_read_bytes:rate5m`, `canfar:user:disk_write_bytes:rate5m` | the session series above | sum by `installation`, `user` | 1m | bytes per second |

`/arc` is CephFS mounted by the node, so `/arc` traffic is in none of these series.

### GPU use: group `canfar-gpu`

NVIDIA's DCGM exporter reports on each GPU and names the Pod that holds it. In these series,
one GPU is one `nvidia.com/gpu` that Kubernetes hands out. On keel-prod that is half of an
H100.

| Query this | Source | Calculation | Every | Value |
|---|---|---|---|---|
| `canfar:session:gpu_used` | `DCGM_FI_PROF_GR_ENGINE_ACTIVE` | `avg_over_time[5m]`, sum per Pod, add the session labels | 1m | GPUs kept busy. `1.5` is one fully busy GPU and one half-busy GPU. |
| `canfar:session:gpu_measured` | `DCGM_FI_PROF_GR_ENGINE_ACTIVE` | count per Pod, add the session labels | 1m | GPUs the exporter reported on |
| `canfar:session:gpu_memory_used_bytes` | `DCGM_FI_DEV_FB_USED` | sum per Pod, add the session labels | 1m | bytes |
| `canfar:session:gpu_memory_total_bytes` | `DCGM_FI_DEV_FB_USED`, `DCGM_FI_DEV_FB_FREE` | sum per Pod, add the session labels | 1m | bytes |
| `canfar:<dim>:gpu_used`, `canfar:<dim>:gpu_measured` | the matching `canfar:session:*` | sum by `installation`, `<dim>`, where `<dim>` is `kind`, `user`, `community` or `cluster_queue` | 1m | GPUs |

`gpu_requested` is in other groups: `canfar-sessions` for each session, `canfar-rollups` and
`canfar-rollups-queue` for the totals.

### By kind, user and installation: group `canfar-rollups`

The totals by kind and by user add up `canfar:session:*` series. The two installation totals
read Jobs instead, because a queued session has no Pod yet.

| Query this | Source | Calculation | Every | Value |
|---|---|---|---|---|
| `canfar:kind:sessions` | `canfar:session:info` | count by `installation`, `kind` | 1m | running session Pods |
| `canfar:kind:users` | `canfar:session:info` | distinct `user` by `installation`, `kind` | 1m | users |
| `canfar:kind:cpu_requested_cores`, `canfar:kind:cpu_limit_cores`, `canfar:kind:cpu_used_cores` | the matching `canfar:session:*` | sum by `installation`, `kind` | 1m | cores |
| `canfar:kind:memory_requested_bytes`, `canfar:kind:memory_limit_bytes`, `canfar:kind:memory_used_bytes` | the matching `canfar:session:*` | sum by `installation`, `kind` | 1m | bytes |
| `canfar:kind:gpu_requested` | `canfar:session:gpu_requested` | sum by `installation`, `kind` | 1m | GPUs |
| `canfar:kind:idle_sessions` | `canfar:session:cpu_used_cores` | Running Pods whose 1-hour average is under 0.05 cores, counted by `installation`, `kind` | 1m | Pods |
| `canfar:user:sessions` | `canfar:session:info` | count by `installation`, `user` | 1m | running session Pods |
| `canfar:user:cpu_requested_cores`, `canfar:user:cpu_used_cores` | the matching `canfar:session:*` | sum by `installation`, `user` | 1m | cores |
| `canfar:user:memory_requested_bytes`, `canfar:user:memory_used_bytes` | the matching `canfar:session:*` | sum by `installation`, `user` | 1m | bytes |
| `canfar:user:gpu_requested` | `canfar:session:gpu_requested` | sum by `installation`, `user` | 1m | GPUs |
| `canfar:installation:queued_sessions` | `kube_job_created`, `kube_job_status_start_time`, `kube_job_labels` | session Jobs created but not started, counted by `installation` | 1m | Jobs |
| `canfar:installation:oldest_queued_seconds` | `kube_job_created`, `kube_job_status_start_time`, `kube_job_labels` | age of the oldest such Job | 1m | seconds |

### By community and ClusterQueue: group `canfar-rollups-queue`

In this table, `<dim>` is `community` or `cluster_queue`. The labels are `installation` and
`<dim>`.

| Query this | Source | Calculation | Every | Value |
|---|---|---|---|---|
| `canfar:<dim>:sessions` | `canfar:session:info` | count by `installation`, `<dim>` | 1m | running session Pods |
| `canfar:<dim>:cpu_requested_cores`, `canfar:<dim>:cpu_used_cores` | the matching `canfar:session:*` | sum by `installation`, `<dim>` | 1m | cores |
| `canfar:<dim>:memory_requested_bytes`, `canfar:<dim>:memory_used_bytes` | the matching `canfar:session:*` | sum by `installation`, `<dim>` | 1m | bytes |
| `canfar:<dim>:gpu_requested` | `canfar:session:gpu_requested` | sum by `installation`, `<dim>` | 1m | GPUs |

### Daily summaries: groups `canfar-daily` and `canfar-daily-memory`

Each rule first finds every Pod's own maximum over the last 24 hours. It then counts the Pods
or takes quantiles across them.

| Query this | Source | Calculation | Every | Value |
|---|---|---|---|---|
| `canfar:kind:pods:1d`, `canfar:kind:users:1d` | `canfar:session:info` | distinct Pods or users in the last day, by `installation`, `kind` | 1h | count |
| `canfar:kind:low_cpu_efficiency_pods:1d` | `canfar:session:cpu_used_cores`, `canfar:session:cpu_requested_cores` | Pods whose peak use was under 10% of their peak request | 1h | Pods |
| `canfar:kind:cpu_requested_cores:pod_max_1d`, `canfar:kind:cpu_used_cores:pod_max_1d`, `canfar:kind:memory_requested_bytes:pod_max_1d`, `canfar:kind:memory_used_bytes:pod_max_1d` | the matching `canfar:session:*` | quantile across Pods of each Pod's peak, by `installation`, `kind`, `quantile` (`0.1`, `0.25`, `0.5`, `0.75`, `0.9`, `1`) | 1h | cores or bytes. `quantile="1"` is the largest Pod. |

### Turn a rollup into hours

A 1-minute rollup has one sample a minute. Add the samples over a window and divide by 60 to
get core-hours, GPU-hours or session-hours:

```promql
# core-hours used by each community in the last 7 days
sum by (community) (sum_over_time(canfar:community:cpu_used_cores{installation="canfar-skaha-prod"}[7d])) / 60
```

### Calculate efficiency

Efficiency is what sessions used, divided by what they held. Add up each side over the window
first, then divide. An average of ratios would give a 1-core session the same weight as a
16-core session.

| Efficiency | Divide | By |
|---|---|---|
| CPU | `cpu_used_cores` | `cpu_requested_cores` |
| Memory | `memory_used_bytes` | `memory_requested_bytes` |
| GPU | `gpu_used` | `gpu_measured` |

```promql
# GPU efficiency of each kind in the last 7 days
sum by (kind) (sum_over_time(canfar:kind:gpu_used{installation="canfar-skaha-prod"}[7d]))
  / sum by (kind) (sum_over_time(canfar:kind:gpu_measured{installation="canfar-skaha-prod"}[7d]))
```

Do not divide `gpu_used` by `gpu_requested`. `gpu_requested` has older history, and it keeps
recording when the exporter reports nothing. That time would count as idle.

### Read a daily summary

A daily summary has one sample an hour, so read it with `last_over_time(...[2h])`. Aggregate
it by the labels that you want to keep. Without the aggregation each series keeps its own
metric name, and Grafana cannot merge them into one table row:

```promql
max by (installation, kind, quantile) (last_over_time(canfar:kind:cpu_used_cores:pod_max_1d{installation="canfar-skaha-prod"}[2h]))
```

## Which dashboard reads what

Every dashboard also reads `canfar_installation_info`.

| Dashboard | uid | Recorded series | Scraped and pushed series |
|---|---|---|---|
| Home | `canfar-home` | `canfar:kind:*`, `canfar:installation:*` | `http.server.request.duration_seconds_count`, `perfpulse_probe_*`, `session_launch_*`, `vospace_listing_*`, `arc_scratch_copy_*`, `arc_usage_*`, `cpu_benchmark_*`, `disk_benchmark_*`, `kube_cronjob_*` |
| Sessions | `canfar-sessions` | `canfar:session:*`, `canfar:job:*` | `kube_job_*` |
| Usage | `canfar-usage` | `canfar:kind:*`, `canfar:user:*`, `canfar:community:*`, `canfar:cluster_queue:*`, `canfar:session:info`, `canfar:job:created` | none |
| User | `canfar-user` | `canfar:session:*`, `canfar:user:*` | none |
| Session Drilldown | `canfar-drilldown` | `canfar:session:*` | `kube_pod_labels`, `kube_pod_info`, and session logs from Loki |
| Health | `canfar-health` | `canfar:installation:queued_sessions`, `canfar:session:*`, `canfar:job:failed` | `kube_pod_*`, `kubelet_volume_stats_*`, `kube_persistentvolumeclaim_*`, `kueue_local_queue_*`, `target_info`, `perfpulse_probe_success` |
| Platform Services | `canfar-services` | none | `kube_deployment_*`, `kube_statefulset_*`, `kube_horizontalpodautoscaler_*`, `kube_pod_*`, `container_*`, `traefik_service_*`, Skaha and Metrics API OTLP series |
| Cluster | `canfar-cluster` | `canfar:session:info`, and the [rules of the monitoring stack](#recording-rules-of-the-monitoring-stack) | `kube_node_*`, `kube_pod_*`, `kubelet_running_pods`, `kueue_*`, `node_*`, `DCGM_FI_*`, `canfar.metrics.readiness` |

To list most of the series that each dashboard reads, run this command. It misses OTLP names,
which are quoted, and names that have no `{` or `[` after them.

```bash
cd dashboards
for f in grafana/*.json; do
	echo "== $(jq -r .uid "$f")"
	jq -r '.. | objects | .expr? // empty' "$f" \
		| grep -oE '[a-zA-Z_:][a-zA-Z0-9_:]*(\{|\[)' | tr -d '{[' | sort -u
done
```

## Render-time placeholders

`helm/templates/dashboards.yaml` replaces these strings in every dashboard file.

| Placeholder | Replaced with |
|---|---|
| `__CANFAR_DS_UID__` | `datasourceUid` |
| `__CANFAR_LOKI_UID__` | `lokiDatasourceUid` |

The render fails when a `__CANFAR_*__` string is left over.

Unless `utf8MetricNames` is on, the chart also rewrites each dotted OTLP name with underscores.
