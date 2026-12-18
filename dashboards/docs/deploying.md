# Deploy the dashboards

The `dashboards` chart in [`../helm`](../helm) installs the dashboards and the Mimir
recording rules. Install it on its own, or through the Skaha chart, which pulls it in as a
dependency under the `grafanaDashboards` key. The values are listed in the
[chart README](../helm/README.md).

## Install once per Grafana

Dashboard uids are fixed strings and global to a Grafana organisation. Two installs that
write to one Grafana write ConfigMaps with the same uids, and the sidecar imports whichever
it saw last. The `grafana_folder` annotation does not separate them.

1. List every installation that shares the Grafana in one `installations` map. For
   keel-prod, use [`../helm/keel-prod-values.yaml`](../helm/keel-prod-values.yaml):

	```yaml
	installations:
	  canfar-skaha-prod: {system: canfar-system-production, workloads: canfar-workloads,
	                      skaha: "https://ws-uv.canfar.net/skaha/v1"}
	rules:
	  enabled: true
	  mimirAddress: http://mimir-distributed-gateway.monitoring.svc
	```

	`system` is the namespace where Skaha and the Metrics API run. `workloads` is the
	namespace where sessions run. `skaha` is optional. Drilldown uses it to link each
	session to its logs.
2. Set `datasourceUid` to a Prometheus-type data source in that Grafana that reads Mimir.
   The default is `mimir`.
3. Set `namespace` to a namespace that the Grafana sidecar watches. The chart puts all the
   dashboard ConfigMaps there. The default is the release namespace, or `canfar-dashboards`
   through the Skaha chart. The rules Job stays in the release namespace. To let the chart
   create the namespace, set `namespaceCreate=true`. If the sidecar does not watch the
   namespace, the dashboards never appear and nothing reports an error.
4. Install:

	```bash
	helm upgrade --install canfar-dashboards dashboards/helm -n canfar-dashboards \
	  --create-namespace -f dashboards/helm/keel-prod-values.yaml
	```

	To install a released version instead of your checkout, replace `dashboards/helm` with
	`oci://images.opencadc.org/platform/dashboards --version <version>`.

The render fails when two installations, or both roles of one installation, claim the same
namespace. The render also fails for more than 10 installations, and for a setting that the
chart does not know.

The rules Job runs after install and after each upgrade, as a Helm hook and an Argo CD
PostSync hook. It syncs the rule groups to the Mimir ruler with
`mimirtool rules sync --id=anonymous`. Sync deletes any group in its rule namespace that
this release did not render, so only one release may write each rule namespace.
PrometheusRule is forbidden on keel-prod, which is why the chart talks to the ruler
directly.

If you turn the rules off or uninstall the live set, the groups stay in Mimir and keep
recording. To delete them, run `mimirtool rules delete-namespace canfar` against the same
address.

## Move an installation to Skaha chart 1.11.0

From 1.11.0, the Skaha chart writes the installation id into the OpenTelemetry settings. The
render fails if your values still set any of these:

- `METRICS_OTEL__SERVICE_NAME`, `METRICS_OTEL__KUBERNETES_NAMESPACE` or
  `OTEL_RESOURCE_ATTRIBUTES` under `metrics.env`
- `OTEL_RESOURCE_ATTRIBUTES` in `deployment.skaha.extraEnv`

Remove them in the commit that raises the chart version. If you remove them earlier, the
Metrics API reports as `canfar-metrics` until the upgrade, and its panels go blank.

The `grafanaDashboards` settings `datasourceName`, `lokiDatasourceName` and
`scrapeIntervalSeconds` are gone. Remove them too.

## Run a dev set beside the live one

To try dashboard changes on keel-prod without touching the live set, install with
`dev=true`:

```bash
helm upgrade --install canfar-dashboards-dev dashboards/helm -n canfar-dashboards-dev \
  --create-namespace -f dashboards/helm/keel-prod-values.yaml --set dev=true
```

The dev set goes in the **CANFAR Science Platform Dev** folder. It adds `-dev` to every
uid, link and tag, and writes its rules to the `canfar-dev` rule namespace. `folder`,
`uidSuffix` and `rules.namespace` override each of these.

Run the same command again after you edit, add or delete a file under `grafana/`. Helm
updates the ConfigMaps and the rules Job syncs again.

A recorded series does not carry its rule namespace. While both sets are installed, the
dev rules and the live rules write the same series. Install only one set of rules at a
time, or turn the dev rules off with `--set rules.enabled=false`.

To remove the dev set and its rule namespace:

```bash
helm uninstall canfar-dashboards-dev -n canfar-dashboards-dev
```

## Check that kube-state-metrics exposes the session labels

The session dashboards join usage to `kube_pod_labels`. kube-state-metrics drops object
labels unless `--metric-labels-allowlist` names them. [Metrics the dashboards
read](metrics.md#session-labels) lists the entries.

Run these queries in Grafana Explore against Mimir. Each must return a count above zero:

```promql
count(kube_pod_labels{label_canfar_net_username!=""})
count(kube_job_labels{label_canfar_net_username!=""})
count(kube_pod_labels{label_kueue_x_k8s_io_cluster_queue_name!=""})
```

If Cluster and Platform Services have data but the session dashboards are empty, the
allowlist is the cause. Those two dashboards read no session labels.

## Check that the rules run

```promql
count by (installation, role) (canfar_installation_info)
count by (installation) (canfar:session:info)
```

The first query returns one series per installation and role. The second returns the
running sessions of each installation. If the first is empty, read the logs of the rules
Job in the release namespace.

## Add the probes

The probe panels on Home fill only when perfpulse runs in that installation.
Install one perfpulse release per installation, in its system namespace. The perfpulse
chart README in `opencadc/perfpulse` lists the values. The probes that the dashboards read
are listed in [Metrics the dashboards read](metrics.md#probe-series).

## Remove the dashboards that were merged

Overview, Communities & Projects, Efficiency & Waste, Platform Health, Capacity, Queue &
Scheduling and Storage were merged into the current eight dashboards. Their ConfigMaps
disappear on upgrade. Grafana keeps its own copy, so delete these uids by hand:
`canfar-overview`, `canfar-communities`, `canfar-efficiency`, `canfar-platform-health`,
`canfar-capacity`, `canfar-queue`, `canfar-storage`.
