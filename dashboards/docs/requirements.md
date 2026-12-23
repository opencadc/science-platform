# What your cluster needs

The dashboards install on any Kubernetes cluster that runs Skaha. A missing metric source
never fails the install. The panels that read it show **No data** or "not measured", and the
other panels work.

## Find what is missing

Run the query in [`../mimir/missing-metrics.promql`](../mimir/missing-metrics.promql) in
Grafana Explore, against the data source that `datasourceUid` names. It returns one row per
missing source, with the panels that stay blank. An empty result means that every source
reports.

`helm install` and `helm upgrade` print the same query with your settings applied. Copy that
one if your Prometheus replaces the dots in OpenTelemetry names, which is its default. Helm does not print it
when the Skaha chart installs the dashboards, and Argo CD never prints it.

## Required

| Requirement | Why | Setting |
|---|---|---|
| Grafana with the dashboard sidecar | The sidecar loads each dashboard from a ConfigMap. | `sidecarLabel`, `sidecarLabelValue`. The defaults match kube-prometheus-stack. |
| A namespace that the sidecar watches | A sidecar that watches other namespaces ignores the dashboards and reports no error. | `namespace` |
| Prometheus or Mimir, with metrics from one Kubernetes cluster | The queries match Pods by namespace and name, so two clusters in one data source would mix. | `datasourceUid` |
| A way to load recording rules | The rules calculate every session total and fill the installation picker. | `rules.enabled`, then either the Prometheus Operator or `rules.mimirAddress` |
| The namespaces of each Skaha installation | Every dashboard except Cluster filters by installation. | `installations` |
| kube-state-metrics | It reports Pods, Jobs and nodes. | none |
| Session labels on `kube_pod_labels` and `kube_job_labels` | They name the user, kind and community of a session. kube-state-metrics drops them by default. | `--metric-labels-allowlist`, listed in [Session labels](metrics.md#session-labels) |
| cAdvisor metrics from the kubelet | They report the CPU and memory that sessions use. | none |

## Optional

| Source | Blank without it | How to turn it on |
|---|---|---|
| node-exporter | node memory, disks and OOM kills on Cluster | Install it. kube-prometheus-stack includes it. |
| Recording rules of kube-prometheus-stack | the totals and the per-node use on Cluster | Keep `defaultRules.create` on. [The list](metrics.md#recording-rules-of-the-monitoring-stack) names each rule. |
| `kubelet_volume_stats_*` | storage use on Health | Use a storage driver that reports volume statistics. |
| Kueue | queues on Cluster | Scrape the Kueue controller. |
| Kueue ClusterQueue resources | quota and use on Cluster | Set `metrics.enableClusterQueueResources: true` in the Kueue configuration. |
| Kueue LocalQueue metrics | LocalQueues and pre-emptions on Health | Kueue 0.17 and later reports them. For an older version, turn on the `LocalQueueMetrics` feature gate. |
| NVIDIA DCGM exporter | GPU use and GPU memory | Scrape it with `honorLabels: false`, so that the session Pod is in `exported_pod`. |
| Traefik | ingress traffic on Platform Services | Scrape Traefik with service labels on. The panels read no other ingress controller. |
| Loki | the two log panels on Session Drilldown | Set `lokiDatasourceUid`. Each log line needs the labels `namespace` and `pod`. |
| Skaha OpenTelemetry | Skaha on Platform Services, **API 5xx** on Home | See [OpenTelemetry](#opentelemetry). |
| Metrics API OpenTelemetry | the Metrics API on Platform Services | See [OpenTelemetry](#opentelemetry). |
| perfpulse | the probes on Home | Install it from `opencadc/perfpulse`. The storage probes measure `/arc`. |

## OpenTelemetry

Skaha and the Metrics API push their own metrics. Turn them on in the Skaha chart with
`telemetry.controller`, `telemetry.otlp.destination` and `metrics.otlp.endpoint`.

Prometheus must keep one resource attribute as a label, or the Metrics API panels stay
blank. It keeps none by default:

```yaml
otlp:
  promote_resource_attributes: [k8s.namespace.name]
```

Prometheus also decides how the names look. By default it replaces the dots with
underscores, as in `http_server_request_duration_seconds_count`. The dashboards expect that.
If your Prometheus sets `translation_strategy: NoUTF8EscapingWithSuffixes`, the dots stay, so
set `utf8MetricNames=true`. The other two strategies leave out the unit suffixes, and the
OpenTelemetry panels do not support them.
