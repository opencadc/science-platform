# Metrics the dashboards read

This page lists every series the CANFAR dashboards read: where it comes from, what labels
it carries, and which dashboard reads it. For why the pipeline has this shape, see
[How the metrics reach a panel](how-it-works.md).

All series are read from one Grafana data source, Mimir (`datasourceUid`, default
`mimir`). The dashboards read no other source.

## Sources

| Source | Writes | Collected by | Scope |
|---|---|---|---|
| kube-state-metrics | `kube_*` | Prometheus scrape | every namespace |
| cAdvisor in the kubelet | `container_*` | Prometheus scrape | every Pod |
| kubelet | `kubelet_volume_stats_*` | Prometheus scrape | volumes the kubelet can stat |
| node-exporter | `node_*` | Prometheus scrape | every node |
| Kueue controller | `kueue_*` | Prometheus scrape | ClusterQueues and LocalQueues |
| Traefik | `traefik_service_*` | Prometheus scrape | every routed backend |
| Skaha (OpenTelemetry Java agent) | `http.*`, `jvm.*`, `target_info` | OTLP push to Prometheus | one per Skaha replica |
| Metrics API (OpenTelemetry Python SDK) | `canfar.metrics.*`, `target_info` | OTLP push to Prometheus | one per Metrics replica |
| perfpulse | `perfpulse_probe_*` and `<function>_<key>` | OTLP push to Prometheus | one sample per probe run |
| Mimir ruler | `canfar_installation_info`, `canfar:*` | recording rules in this chart | per installation |

Prometheus on keel-prod remote-writes everything to Mimir, which stamps
`cluster="keel-prod"`. No dashboard selects on `cluster`.

## Installation identity

The chart records one series per installation and role from the `installations` map in
its values.

| Series | Labels | Value |
|---|---|---|
| `canfar_installation_info` | `installation` (Skaha release name), `role` (`system` or `workloads`), `namespace`, `skaha_url` (optional) | `1` |

`role="system"` is the namespace where Skaha and the Metrics API run. `role="workloads"`
is the namespace where sessions run. Every recording rule joins on this series, so every
`canfar:*` output carries `installation`.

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
| Accelerator | `canfar.net/accelerator` | `label_canfar_net_accelerator` | not recorded |
| Community | `canfar.net/community` | `label_canfar_net_community` | `community` |
| Project | `canfar.net/project` | `label_canfar_net_project` | `project` |
| Desktop app | `canfar.net/app-id` | `label_canfar_net_app_id` | not recorded |
| ClusterQueue | `kueue.x-k8s.io/cluster-queue-name` (Pod, set by Kueue) | `label_kueue_x_k8s_io_cluster_queue_name` | not recorded |
| LocalQueue | `kueue.x-k8s.io/local-queue-name` (Pod, set by Kueue) | `label_kueue_x_k8s_io_local_queue_name` | not recorded |
| Probe | `perfpulse.opencadc.org/probe` (CronJob) | `label_perfpulse_opencadc_org_probe` | not recorded |

kube-state-metrics exposes a label only when `--metric-labels-allowlist` names it. The
allowlist needs these entries:

```text
pods=[canfar.net/id,canfar.net/username,canfar.net/name,canfar.net/kind,canfar.net/job,canfar.net/flavor,canfar.net/accelerator,canfar.net/community,canfar.net/project,canfar.net/app-id,kueue.x-k8s.io/cluster-queue-name,kueue.x-k8s.io/local-queue-name]
jobs=[<the same list>]
cronjobs=[perfpulse.opencadc.org/probe]
```

On keel-prod the allowlist is `*`, so every label is exposed.

A session is any Pod or Job with a non-empty `label_canfar_net_username`. The GPU count is
the `nvidia_com_gpu` resource request, not a label. `canfar.net/accelerator` is only `gpu`
or `none`.

`project` is the Kueue LocalQueue dimension and `community` the ClusterQueue dimension
([CADC-15910](https://herzberg.atlassian.net/browse/CADC-15910)). Skaha sets both to
`default` when a launch names neither, so a large `default` bucket means that the launch
did not set them. The dashboards do not read `canfar.net/cluster` or `canfar.net/site`.

## Scraped series

The table lists each scraped series a dashboard reads. Home reads only recorded series and
probe series.

| Series | What it measures | Read by |
|---|---|---|
| `kube_pod_labels` | session identity, joined to usage | Sessions, Usage, Drilldown, Health, Cluster, rules |
| `kube_pod_info` | Pod to node and to Skaha host | Drilldown, Services, Cluster |
| `kube_pod_status_phase` | Pod phase; usage counts Running Pods only | Sessions, Health, Services, Cluster, rules |
| `kube_pod_status_reason` | eviction | Health |
| `kube_pod_status_ready` | readiness of system Pods | Services |
| `kube_pod_container_resource_requests`, `kube_pod_container_resource_limits` | CPU, memory, GPU and ephemeral storage asked for | Sessions, Drilldown, Health, Services, Cluster, rules |
| `kube_pod_container_status_terminated_reason` | why a container stopped now | Health, rules |
| `kube_pod_container_status_last_terminated_reason` | why a restarted container stopped | Health |
| `kube_pod_container_status_restarts_total` | restarts | Health, Services |
| `kube_pod_container_status_waiting_reason` | `CrashLoopBackOff`, `ImagePullBackOff` | Services |
| `kube_pod_container_info` | image per container | Services |
| `kube_job_created`, `kube_job_status_start_time` | queue wait, queued sessions | Sessions, rules |
| `kube_job_status_active`, `_succeeded`, `_failed`, `_completion_time` | session outcome and duration | Sessions |
| `kube_job_labels` | session identity of a Job | Sessions, rules |
| `kube_cronjob_labels`, `kube_cronjob_status_last_schedule_time`, `kube_cronjob_status_last_successful_time` | probe freshness | Health |
| `kube_deployment_*`, `kube_statefulset_*`, `kube_horizontalpodautoscaler_*` | replicas of system workloads | Services |
| `kube_node_status_allocatable`, `kube_node_status_condition`, `kube_node_spec_unschedulable` | node room and health | Cluster |
| `kube_persistentvolumeclaim_resource_requests_storage_bytes` | claim size, the fallback capacity | Health |
| `container_cpu_usage_seconds_total` | CPU used | Sessions, Usage, Drilldown, Services, Cluster, rules |
| `container_memory_working_set_bytes` | memory used | Sessions, Usage, Drilldown, Services, Cluster, rules |
| `container_network_receive_bytes_total`, `container_network_transmit_bytes_total` | Pod `eth0` traffic | Drilldown, rules |
| `container_fs_reads_bytes_total`, `container_fs_writes_bytes_total` | local-disk traffic: `/scratch` and the container layer | Drilldown, rules |
| `kubelet_volume_stats_capacity_bytes`, `kubelet_volume_stats_used_bytes` | statfs of a mounted volume | Health |
| `node_vmstat_oom_kill` | kernel OOM kills per node | Cluster |
| `node_disk_*` | node disk throughput and latency | Cluster |
| `kueue_pending_workloads`, `kueue_admitted_active_workloads`, `kueue_admission_*`, `kueue_evicted_workloads_total` | ClusterQueue backlog and admission | Cluster |
| `kueue_cluster_queue_nominal_quota`, `kueue_cluster_queue_resource_usage` | ClusterQueue quota and use | Cluster |
| `kueue_local_queue_pending_workloads`, `kueue_local_queue_admitted_active_workloads`, `kueue_local_queue_reserving_active_workloads` | LocalQueue backlog | Health |
| `traefik_service_requests_total`, `traefik_service_request_duration_seconds_bucket` | traffic to each system backend | Services |

## OpenTelemetry series

Skaha and the Metrics API push OTLP to Prometheus's OTLP receiver. Prometheus keeps the
dots in metric and label names, so a query quotes them: `{"jvm.memory.used_bytes"}`.

| Service | `job` | Series | Read by |
|---|---|---|---|
| Skaha | `<installation>/skaha-controller` | `http.server.request.duration_seconds_*` (label `http.route`, `http.response.status_code`), `http.client.request.duration_seconds_bucket`, `jvm.memory.*`, `jvm.gc.duration_seconds_*`, `jvm.thread.count`, `jvm.cpu.time_seconds_total`, `target_info` | Services |
| Metrics API | `<installation>/skaha-metrics` | `canfar.metrics.compute.duration_seconds_*` (labels `metrics.scope`, `result.status`), `canfar.metrics.cache.lookups_total` (`cache.result`), `canfar.metrics.cache.leases_total` (`lease.outcome`), `canfar.metrics.cache.fill.duration_seconds_count`, `canfar.metrics.cache.age_seconds_bucket`, `canfar.metrics.provider.duration_seconds_bucket`, `canfar.metrics.provider.errors_total` (`provider.name`), `canfar.metrics.redis.duration_seconds_*` (`db.operation.name`), `canfar.metrics.redis.health`, `canfar.metrics.readiness`, `target_info` | Services |

The Skaha chart sets `service.namespace` to the installation id, so `job` is
`<installation>/<service>`. Installations deployed before that chart export a bare `job`.
The selectors accept both forms.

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
that runs in a session, so `arc_usage` run as a session probe would also push
`arc_usage_create_seconds`. The keel-prod schedule is the hand-installed `perfpulse`
release in `canfar-perfpulse`.

Home and Health read every probe series through a range function such as
`last_over_time(...[1h])`, because no sample exists between two runs. Cluster reads
`cpu_benchmark_*` and `disk_benchmark_*`.

## Recording rules

[`../mimir/rules.yaml`](../mimir/rules.yaml) holds the static rules. The chart renders the
`canfar-installations` group from `installations` in front of them, and a Job syncs all
groups to the Mimir ruler with `mimirtool rules sync`. The rule namespace is `canfar`, or
`canfar-dev` for a dev install. Rules in one group run in order, so a later rule reads an
earlier one in the same evaluation.

To count the static rules:

```bash
grep -c 'record:' dashboards/mimir/rules.yaml
```

### `canfar-sessions`, every minute

| Series | Labels | Value |
|---|---|---|
| `canfar:session:info` | `installation`, `namespace`, `pod`, `session`, `user`, `kind`, `flavor`, `community`, `project` | `1` for each Running session Pod |
| `canfar:session:cpu_requested_cores`, `canfar:session:cpu_limit_cores` | as `canfar:session:info` | cores |
| `canfar:session:cpu_used_cores` | as `canfar:session:info` | cores, a 5-minute rate |
| `canfar:session:memory_requested_bytes`, `canfar:session:memory_limit_bytes` | as `canfar:session:info` | bytes |
| `canfar:session:memory_used_bytes` | as `canfar:session:info` | working set, bytes |
| `canfar:session:gpu_requested` | as `canfar:session:info` | GPUs |
| `canfar:session:queue_wait_seconds` | as `canfar:session:info` | Job start time minus Job creation time |
| `canfar:session:phase` | `installation`, `namespace`, `pod`, `session`, `user`, `kind`, `phase` | `1` for each session Pod in any phase |
| `canfar:session:terminated` | `installation`, `namespace`, `pod`, `session`, `user`, `kind`, `reason` | `1` once the container stopped: `Completed` is exit 0, `Error` a non-zero exit, `OOMKilled` |

### `canfar-io`, every minute

| Series | Labels | Value |
|---|---|---|
| `canfar:session:network_receive_bytes:rate5m`, `canfar:session:network_transmit_bytes:rate5m` | as `canfar:session:info` | bytes per second on the Pod's `eth0` |
| `canfar:session:disk_read_bytes:rate5m`, `canfar:session:disk_write_bytes:rate5m` | as `canfar:session:info` | bytes per second on the node's local disk |
| `canfar:user:network_receive_bytes:rate5m`, `canfar:user:network_transmit_bytes:rate5m`, `canfar:user:disk_read_bytes:rate5m`, `canfar:user:disk_write_bytes:rate5m` | `installation`, `user` | the sums of the session series |

`/arc` is CephFS mounted by the node, so `/arc` traffic is in none of these series.

### `canfar-rollups`, every minute

| Series | Labels | Value |
|---|---|---|
| `canfar:kind:sessions`, `canfar:kind:users` | `installation`, `kind` | running session Pods, distinct users |
| `canfar:kind:cpu_requested_cores`, `_cpu_limit_cores`, `_cpu_used_cores`, `_memory_requested_bytes`, `_memory_limit_bytes`, `_memory_used_bytes` | `installation`, `kind` | sums of the session series |
| `canfar:kind:idle_sessions` | `installation`, `kind` | running Pods that averaged under 0.05 cores over the last hour |
| `canfar:user:sessions`, `canfar:user:cpu_requested_cores`, `_cpu_used_cores`, `_memory_requested_bytes`, `_memory_used_bytes`, `_gpu_requested` | `installation`, `user` | sums of the session series |
| `canfar:installation:queued_sessions` | `installation` | session Jobs created but not started |
| `canfar:installation:oldest_queued_seconds` | `installation` | age of the oldest such Job |

### `canfar-daily` and `canfar-daily-memory`, every hour

Each rule first takes each Pod's own maximum over the trailing day.

| Series | Labels | Value |
|---|---|---|
| `canfar:kind:pods:1d`, `canfar:kind:users:1d` | `installation`, `kind` | session Pods and users in the last day |
| `canfar:kind:low_cpu_efficiency_pods:1d` | `installation`, `kind` | Pods whose peak use was under 10% of their peak request |
| `canfar:kind:cpu_requested_cores:pod_max_1d`, `canfar:kind:cpu_used_cores:pod_max_1d`, `canfar:kind:memory_requested_bytes:pod_max_1d`, `canfar:kind:memory_used_bytes:pod_max_1d` | `installation`, `kind`, `quantile` (`0.1`, `0.25`, `0.5`, `0.75`, `0.9`, `1`) | the quantile across Pods of each Pod's peak; `1` is the largest Pod |

The Mimir ruler on keel-prod allows 20 rules in a group. The chart fails the render for
more than 10 installations, because each one records two rules.

## Which dashboard reads what

| Dashboard | uid | Recorded series | Scraped and pushed series |
|---|---|---|---|
| Home | `canfar-home` | `canfar:kind:*`, `canfar:installation:*`, `canfar:session:queue_wait_seconds` | `perfpulse_probe_success`, `session_launch_start_seconds`, `vospace_listing_home_seconds`, `arc_scratch_copy_*`, `arc_usage_used_ratio` |
| Sessions | `canfar-sessions` | none | `kube_pod_*`, `kube_job_*`, `container_cpu_*`, `container_memory_*` |
| Usage | `canfar-usage` | `canfar:kind:*`, `canfar:user:*`, `canfar:session:info`, `canfar:session:gpu_requested` | `kube_pod_labels`, `container_cpu_*`, `container_memory_*` |
| User | `canfar-user` | `canfar:session:*`, `canfar:user:*` | none |
| Session Drilldown | `canfar-drilldown` | none | `kube_pod_*`, `container_*` |
| Health | `canfar-health` | `canfar:installation:queued_sessions`, `canfar:session:queue_wait_seconds`, `canfar:session:cpu_requested_cores` | probe series, `kube_cronjob_*`, `kube_pod_*`, `kubelet_volume_stats_*`, `kube_persistentvolumeclaim_*`, `kueue_local_queue_*`, `target_info` |
| Platform Services | `canfar-services` | none | `kube_deployment_*`, `kube_statefulset_*`, `kube_horizontalpodautoscaler_*`, `kube_pod_*`, `container_*`, `traefik_service_*`, Skaha and Metrics API OTLP series |
| Cluster | `canfar-cluster` | none | `kube_node_*`, `kube_pod_*`, `container_*`, `kueue_*`, `node_disk_*`, `node_vmstat_oom_kill`, `cpu_benchmark_*`, `disk_benchmark_*` |

To list the series each dashboard reads:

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
| `__CANFAR_SCRAPE_S__` | `scrapeIntervalSeconds` |

The render fails when a `__CANFAR_*__` string is left over.
