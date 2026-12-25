# CANFAR Science Platform dashboards

Eight Grafana dashboards cover every CANFAR installation that shares one Grafana. Every
panel reads one Prometheus or Mimir data source, except the two log panels on Session
Drilldown, which read Loki.

`dashboards/` sits beside `skaha/` and `metrics/` in this repository, and it has its own
Helm chart:

| Path | Holds |
|---|---|
| [`../grafana`](../grafana) | the dashboards, as plain Grafana JSON |
| [`../mimir/rules.yaml`](../mimir/rules.yaml) | the recording rules |
| [`../mimir/missing-metrics.promql`](../mimir/missing-metrics.promql) | a query that lists the metric sources your cluster lacks |
| [`../helm`](../helm) | the `dashboards` chart. It turns each dashboard into a ConfigMap for the Grafana sidecar and loads the rules into Prometheus or Mimir. |
| [`template.json`](template.json) | a small dashboard to copy when you add one |
| [`models`](models) | the TLA+ models behind the charts in [How the metrics reach a panel](how-it-works.md) |

The Skaha chart in [`../../helm`](../../helm) pulls in `dashboards` as a dependency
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
Cluster describes the nodes and queues that all installations share, so it has no
installation picker. Every dashboard links to Home and to the others, and the links keep
the installations that you picked. They keep the time range too, except the menu on Usage
and User. Each dashboard answers its own question. A dashboard links to a number that
belongs to another dashboard instead of repeating it.

## Read more

| To | Read |
|---|---|
| filter and share a view, query the rollups yourself, make your own copy, or change the chart settings | [Fit the dashboards to your needs](customizing.md) |
| add a panel, a dashboard, a rule or a measurement | [Add or change a dashboard](editing.md) |
| check which metric sources your cluster needs, and what is blank without them | [What your cluster needs](requirements.md) |
| install the chart, or run a dev set beside the live one | [Deploy the dashboards](deploying.md) |
| look up a source, series, label, probe or recording rule | [Metrics the dashboards read](metrics.md) |
| understand the pipeline and what the dashboards cannot show | [How the metrics reach a panel](how-it-works.md) |

Agents that work in this folder start with [`../AGENTS.md`](../AGENTS.md).
