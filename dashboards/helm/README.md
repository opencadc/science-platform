# canfar-dashboards

CANFAR Science Platform Grafana dashboards and the Mimir recording rules they read

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

The dashboards are in [`../grafana`](../grafana), the recording rules in
[`../mimir`](../mimir), and the docs in [`../docs`](../docs/README.md). This chart reads
the first two through the `grafana` and `mimir` links in this directory.

Install it on its own, or through the Skaha chart, which imports it under the
`grafanaDashboards` key. A dev set beside the live one on keel-prod, from the repository
root:

```bash
helm upgrade --install canfar-dashboards-dev dashboards/helm -n canfar-dashboards-dev \
  --create-namespace -f dashboards/helm/keel-prod-values.yaml --set dev=true
```

`helm uninstall canfar-dashboards-dev -n canfar-dashboards-dev` removes it, including its
Mimir rules.

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| annotations | object | `{}` | Extra annotations on every dashboard ConfigMap. |
| datasourceName | string | `"Mimir"` | Display name shown for `datasourceUid` in the data source picker. |
| datasourceUid | string | `"mimir"` | Uid of the Prometheus-compatible data source the dashboards query. |
| dev | bool | `false` | Deploy the dev set beside the live one. |
| folder | string | `""` | Grafana folder, via the `grafana_folder` annotation. Empty: `CANFAR Science Platform`, or `CANFAR Science Platform Dev` when `dev`. |
| installations | object | `{}` | Installation id (Skaha release name) to its `{system, workloads}` namespaces. |
| lokiDatasourceName | string | `"Loki"` | Display name shown for `lokiDatasourceUid` in the logs source picker. |
| lokiDatasourceUid | string | `"loki"` | Uid of the Loki data source backing the Session Drilldown logs panel. |
| namespace | string | `""` | Namespace for the dashboard ConfigMaps. Empty: the release namespace. |
| namespaceCreate | bool | `false` | Create `namespace` when it differs from the release namespace. |
| rules.enabled | bool | `false` | Record `canfar_installation_info` from `installations`, plus `mimir/rules.yaml`, in the Mimir ruler. |
| rules.image | string | `"grafana/mimirtool:3.2.5"` | mimirtool image the rules Jobs run. |
| rules.mimirAddress | string | `""` | Mimir base URL for the ruler API (mimirtool adds the path). Required when enabled. |
| rules.namespace | string | `""` | Mimir rule namespace the Job syncs. Empty: `canfar`, or `canfar-dev` when `dev`. |
| rules.resources | object | `{"limits":{"memory":"128Mi"},"requests":{"cpu":"10m","memory":"32Mi"}}` | Resources for the rules Jobs. |
| scrapeIntervalSeconds | int | `15` | Scrape interval of container metrics, in seconds, used to integrate gauges into hours. |
| serviceAccount.annotations | object | `{}` | Annotations on the ServiceAccount. |
| serviceAccount.create | bool | `true` | Create a ServiceAccount for the rules Jobs. |
| serviceAccount.name | string | `""` | Name of the ServiceAccount. Empty: the chart fullname. |
| sidecarLabel | string | `"grafana_dashboard"` | Label the Grafana sidecar selects on. |
| sidecarLabelValue | string | `"1"` | Value for `sidecarLabel`. |
| uidSuffix | string | `""` | Suffix for every dashboard uid, cross-link and `canfar` tag. Empty: none, or `-dev` when `dev`. |
