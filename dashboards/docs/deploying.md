# Deploy the dashboards

The `dashboards` chart in [`../helm`](../helm) installs the dashboards and their
recording rules. Install it on its own, or through the Skaha chart, which pulls it in as a
dependency under the `grafanaDashboards` key. The [chart README](../helm/README.md)
lists the values.

## Install once per Grafana

Dashboard uids are fixed strings and global to a Grafana organisation. Two installs that
write to one Grafana write ConfigMaps with the same uids, and the sidecar imports whichever
it saw last. The `grafana_folder` annotation does not separate them.

1. Read [What your cluster needs](requirements.md). Only the sources under
   [Required](requirements.md#required) must exist before you install.
2. Write a values file that lists every installation that shares the Grafana:

	```yaml
	installations:
	  my-skaha:
	    system: skaha-system
	    workloads: skaha-workload
	    skaha: https://skaha.example.org/skaha/v1
	rules:
	  enabled: true
	```

	The key is the Skaha release name. `system` is the namespace where Skaha and the Metrics
	API run. `workloads` is the namespace where sessions run. `skaha` is optional. Drilldown
	uses it to link each session to its logs.
3. Choose how to [load the recording rules](#load-the-recording-rules).
4. Set `datasourceUid` to the uid of the Prometheus or Mimir data source that holds the
   rules' output. The default, `prometheus`, is the one that kube-prometheus-stack creates.
5. Set `namespace` to a namespace that the Grafana sidecar watches. The chart puts all the
   dashboard ConfigMaps there. The default is the release namespace. To let the chart create
   the namespace, set `namespaceCreate=true`. If the sidecar does not watch the namespace, the
   dashboards never appear and nothing reports an error.
6. Install:

	```bash
	helm upgrade --install canfar-dashboards oci://images.opencadc.org/platform/dashboards \
	  --version <version> -n canfar-dashboards --create-namespace -f my-values.yaml
	```

	To install your checkout instead, replace the `oci://` address and `--version` with
	`dashboards/helm`.
7. Wait a few minutes, then run the query that Helm printed. It lists the metric sources that
   your cluster does not have.

On keel-prod, use [`../helm/keel-prod-values.yaml`](../helm/keel-prod-values.yaml) as the values
file.

The folder comes from the `grafana_folder` annotation. Grafana's sidecar reads it only when
its `folderAnnotation` setting names it. Otherwise the dashboards go in the default folder.

The render fails when two installations, or both roles of one installation, claim the same
namespace. The render also fails for a setting that the chart does not know.

## Load the recording rules

The chart loads the rules in one of two ways. `rules.mimirAddress` picks the way.

**With the Prometheus Operator.** Leave `rules.mimirAddress` empty. The chart creates a
PrometheusRule in the release namespace. By default, kube-prometheus-stack loads only the
rules that carry its release label, so set that label:

```yaml
rules:
  enabled: true
  labels:
    release: kube-prometheus-stack
```

**With the Mimir ruler.** Use it when Grafana reads Mimir, or when you may not create a
PrometheusRule:

```yaml
rules:
  enabled: true
  mimirAddress: http://mimir-gateway.monitoring.svc
```

A Job runs `mimirtool rules sync` after install and after each upgrade, as a Helm hook and an
Argo CD PostSync hook. Sync deletes any group in its rule namespace that this release did not
render, so only one release may write each rule namespace. The render fails for more than 10
installations, because a Mimir rule group holds 20 rules by default.

- If Mimir has several tenants, set `rules.mimirTenant`. The default is `anonymous`.
- If Mimir needs a login, create a Secret in the release namespace and name it in
  `rules.mimirSecret`. Its keys are the environment variables of `mimirtool`, such as
  `MIMIR_API_USER` and `MIMIR_API_KEY`.
- If your cluster pulls images from a private registry, set `rules.image`. Set
  `serviceAccount.create=false` and `serviceAccount.name` to a ServiceAccount that has the pull
  secret.

If you turn the rules off or uninstall the live set, the groups stay in Mimir and keep
recording. To delete them, run `mimirtool rules delete-namespace canfar` against the same
address and tenant. A PrometheusRule goes away with the release.

## Move an installation to Skaha chart 1.11.0

From 1.11.0, the Skaha chart writes the installation id into the OpenTelemetry settings. The
render fails if your values still set any of these:

- `METRICS_OTEL__SERVICE_NAME`, `METRICS_OTEL__KUBERNETES_NAMESPACE` or
  `OTEL_RESOURCE_ATTRIBUTES` under `metrics.env`
- `OTEL_RESOURCE_ATTRIBUTES` in `deployment.skaha.extraEnv`

Remove them in the commit that raises the chart version. If you remove them earlier, the
Metrics API reports as `canfar-metrics` until the upgrade, and its panels go blank.

From 1.11.0, the Skaha chart also sends every session through a LocalQueue for its user. In the
same commit:

- Set `deployment.skaha.sessions.communities`, with one entry that has `default: true` and a
  `clusterQueue`. Remove `queueName` and `rbac` under `deployment.skaha.sessions.kueue`. The
  render fails if you skip this.
- Give that entry the same name as the `canfar.net/community` label of its ClusterQueue. If they
  differ, or the label is missing, every launch returns 503.
- Set `deployment.skaha.image` to a Skaha release after 1.7.0. An older image ignores
  `communities`, and starts every session without a queue.
- If `metrics.rbac.enabled` is false, let the Skaha ServiceAccount `get` the ClusterQueue. If
  `rbac.create` is false, let it `create`, `get` and `patch` LocalQueues in the session
  namespace. Without this access, every launch returns 503.

The render does not check the last three.
[About per-user LocalQueue routing](../../docs/design/local-queue-job-routing.md) explains the
queues.

The `grafanaDashboards` settings `datasourceName`, `lokiDatasourceName` and
`scrapeIntervalSeconds` are gone. Remove them too.

If this release has the dashboards enabled, set `installations` and `rules` under
`grafanaDashboards`, as in [Install once per Grafana](#install-once-per-grafana). The render
passes without them, but every dashboard except Cluster stays blank.

Three defaults changed, because the old ones matched only keel-prod. If you relied on them, set
them yourself:

| Setting under `grafanaDashboards` | Old default | New default |
|---|---|---|
| `namespace` | `canfar-dashboards` | the release namespace |
| `datasourceUid` | `mimir` | `prometheus` |
| `utf8MetricNames` | dots were always kept | `false`, so the queries use underscores |

## Run a dev set beside the live one

To try dashboard changes on keel-prod without touching the live set, install with
`dev=true`:

```bash
helm upgrade --install canfar-dashboards-dev dashboards/helm -n canfar-dashboards-dev \
  --create-namespace -f dashboards/helm/keel-prod-values.yaml --set dev=true
```

The dev set goes in the **CANFAR Science Platform Dev** folder. It adds `-dev` to every
dashboard uid, to every link between dashboards and to the `canfar` tag. With the Mimir
ruler, its rules go to the `canfar-dev` rule namespace. `folder`, `uidSuffix` and
`rules.namespace` override each of these.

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

Run these queries in Grafana Explore. Each must return a count above zero:

```promql
count(kube_pod_labels{label_canfar_net_username!=""})
count(kube_job_labels{label_canfar_net_username!=""})
count(kube_pod_labels{label_kueue_x_k8s_io_cluster_queue_name!=""})
```

If Cluster and Platform Services have data but the session dashboards are empty, the
allowlist is the cause. Those two dashboards do not need the session labels, except for two
panels on Cluster: **Session pods outside the map** and the Sessions column of **Node
inventory**.

## Check that the rules run

```promql
count by (installation, role) (canfar_installation_info)
count by (installation) (canfar:session:info)
```

The first query returns one series per installation and role. The second returns the
running sessions of each installation. If the first is empty, read the logs of the rules
Job in the release namespace.

## Add the probes

The probe panels on Home fill only when perfpulse runs in that installation. Install one
perfpulse release per installation, in its system namespace. The perfpulse chart README in
`opencadc/perfpulse` lists the values. [Metrics the dashboards read](metrics.md#probe-series)
lists the probes that the dashboards read.

## Remove the dashboards that were merged

Overview, Communities & Projects, Efficiency & Waste, Platform Health, Capacity, Queue &
Scheduling and Storage were merged into the current eight dashboards. Their ConfigMaps
disappear on upgrade. Grafana keeps its own copy, so delete these uids by hand:
`canfar-overview`, `canfar-communities`, `canfar-efficiency`, `canfar-platform-health`,
`canfar-capacity`, `canfar-queue`, `canfar-storage`.
