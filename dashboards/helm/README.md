# dashboards

CANFAR Science Platform Grafana dashboards and the Mimir recording rules they read

The dashboards are in [`../grafana`](../grafana), the recording rules in
[`../mimir`](../mimir), and the docs in [`../docs`](../docs/README.md). This chart reads
the first two through the `grafana` and `mimir` links in this directory.

Install it on its own, or through the Skaha chart, which imports it under the
`grafanaDashboards` key. On a cluster that runs kube-prometheus-stack, this is the smallest
useful install:

```bash
helm upgrade --install canfar-dashboards oci://images.opencadc.org/platform/dashboards \
  -n monitoring --set rules.enabled=true --set rules.labels.release=kube-prometheus-stack \
  --set installations.my-skaha.system=skaha-system \
  --set installations.my-skaha.workloads=skaha-workload
```

[What your cluster needs](../docs/requirements.md) lists the metric sources and the panels that
stay blank without each one. The notes that Helm prints include a query that finds the missing
sources.

To install a dev set beside the live one on keel-prod, run this from the repository root:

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
| datasourceUid | string | `"prometheus"` | Uid of the Prometheus or Mimir data source that every panel queries. It must hold the output of the recording rules and the metrics of one Kubernetes cluster. |
| dev | bool | `false` | Deploy the dev set beside the live one. |
| folder | string | `""` | Grafana folder, set through the `grafana_folder` annotation. Empty uses `CANFAR Science Platform`, or `CANFAR Science Platform Dev` when `dev` is true. |
| installations | object | `{}` | Settings of each installation. The key is the installation id, which is the Skaha release name. `system` is the namespace of that release, and `workloads` is its session namespace. `skaha` is optional. It is the URL of the public Skaha API, such as https://skaha.example.org/skaha/v1, and Drilldown uses it to link a session to its logs. |
| lokiDatasourceUid | string | `"loki"` | Uid of the Loki data source that the Session Drilldown log panels query. |
| namespace | string | `""` | Namespace for the dashboard ConfigMaps. Empty uses the release namespace. |
| namespaceCreate | bool | `false` | Create `namespace` when it differs from the release namespace. |
| rules.enabled | bool | `false` | Load the recording rules, with `canfar_installation_info` from `installations`. When `mimirAddress` is empty, the chart loads them as a PrometheusRule, which needs the Prometheus Operator. |
| rules.image | string | `"grafana/mimirtool:3.2.5@sha256:817b078c653c4d9705496cba281ff5596bf0d5c1d46129bced583e834090b18b"` | mimirtool image the rules Jobs run, pinned by digest. |
| rules.labels | object | `{}` | Extra labels on the PrometheusRule. kube-prometheus-stack loads only rules labelled `release: <its release name>` by default. |
| rules.mimirAddress | string | `""` | Mimir base URL for the ruler API, without a path. When set, a Job loads the rules into the Mimir ruler after each install and upgrade. |
| rules.mimirSecret | string | `""` | Secret with `mimirtool` login settings, such as `MIMIR_API_USER` and `MIMIR_API_KEY`, or `MIMIR_AUTH_TOKEN`. Empty sends no login. |
| rules.mimirTenant | string | `"anonymous"` | Mimir tenant that receives the rules. |
| rules.namespace | string | `""` | Mimir rule namespace the Job syncs. Empty uses `canfar`, or `canfar-dev` when `dev` is true. |
| rules.resources | object | `{"limits":{"memory":"128Mi"},"requests":{"cpu":"10m","memory":"32Mi"}}` | Resources for the rules Jobs. |
| serviceAccount.annotations | object | `{}` | Annotations on the ServiceAccount. |
| serviceAccount.create | bool | `true` | Create a ServiceAccount for the rules Jobs. |
| serviceAccount.name | string | `""` | Name of the ServiceAccount. Empty uses the chart fullname, or `default` when `create` is false. |
| sidecarLabel | string | `"grafana_dashboard"` | Label the Grafana sidecar selects on. |
| sidecarLabelValue | string | `"1"` | Value for `sidecarLabel`. |
| uidSuffix | string | `""` | Suffix for every dashboard uid, cross-link and `canfar` tag. Empty adds no suffix, or `-dev` when `dev` is true. |
| utf8MetricNames | bool | `false` | Query OpenTelemetry names with their dots. Set it when Prometheus uses `translation_strategy: NoUTF8EscapingWithSuffixes`. |
