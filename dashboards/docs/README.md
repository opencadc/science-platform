# CANFAR Science Platform dashboards

Eight Grafana dashboards cover every CANFAR installation that shares one Grafana. Every
panel reads Mimir, except the Session Drilldown logs panel, which reads Loki.

`dashboards/` sits beside `skaha/` and `metrics/` in this repository, and it has its own
Helm chart:

| Path | Holds |
|---|---|
| [`../grafana`](../grafana) | the dashboards, as plain Grafana JSON |
| [`../mimir/rules.yaml`](../mimir/rules.yaml) | the recording rules |
| [`../helm`](../helm) | the `canfar-dashboards` chart. It turns each dashboard into a ConfigMap for the Grafana sidecar and syncs the rules to the Mimir ruler. |
| [`models`](models) | the TLA+ models behind the charts in [How the metrics reach a panel](how-it-works.md) |

The Skaha chart in [`../../helm`](../../helm) pulls in `canfar-dashboards` as a dependency
under the `grafanaDashboards` key, off by default. The chart also installs on its own.

## The dashboards

| Dashboard | uid | Scope | Question it answers |
|---|---|---|---|
| **Home** | `canfar-home` | installation | Is CANFAR OK right now? One row per installation: does a session start, is storage fast, is anything queued or failing. Click a stat to see its time series. The Probes row holds every perfpulse result. |
| **Sessions** | `canfar-sessions` | installation | What is running now, and who holds it? Live sessions, kinds, communities and queues, and where held capacity sits idle. |
| **Usage** | `canfar-usage` | installation | Who used how much over a period? Totals, efficiency and the typical session of each kind, over a day, a week, a month or all time. |
| **User** | `canfar-user` | installation | What has one user held and used, and how did each of their sessions end? |
| **Session Drilldown** | `canfar-drilldown` | installation | What did one session do? |
| **Health** | `canfar-health` | installation | What is stuck, failing or killed? Sessions waiting to start, terminations, evictions, OOM kills, volumes and coverage. |
| **Platform Services** | `canfar-services` | installation | Is every system workload up, what traffic reaches it, and what do Skaha and the Metrics API report? |
| **Cluster** | `canfar-cluster` | shared | Is there room on the cluster, is Kueue admitting, and are the nodes healthy? |

An installation-scoped dashboard filters every query by the `$installation` picker.
Cluster describes the nodes and queues that all installations share, so it has no picker.
Every dashboard links to Home and to the others, with the same installations and time range.
Each dashboard answers its own question. A number that belongs to another dashboard links
there instead of being repeated.

## Read more

- [Deploy the dashboards](deploying.md): install the chart, run a dev set beside the live
  one, and check the prerequisites.
- [Metrics the dashboards read](metrics.md): every source, series, label, probe and
  recording rule.
- [How the metrics reach a panel](how-it-works.md): the pipeline, how a session and a probe
  run appear in the metrics, and what the dashboards cannot show.
- [Edit a dashboard](editing.md): change a dashboard or a rule, the CI checks, and the
  query rules that keep panels correct.
