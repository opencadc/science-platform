# Fit the dashboards to your needs

Pick the first row that gives you what you need. Each row takes more work than the one above
it.

| You want | Go to | You need |
|---|---|---|
| one installation, user, kind or period | [Filter a dashboard and share the view](#filter-a-dashboard-and-share-the-view) | a Grafana login |
| a number that no panel shows | [Ask your own question](#ask-your-own-question) | permission to use Explore |
| your own layout, for you or your team | [Make your own copy](#make-your-own-copy) | the Editor role |
| different namespaces, data sources or folder for everyone | [Change the installation's settings](#change-the-installations-settings) | access to the Helm values |
| a new panel or dashboard for everyone | [Add a panel or a dashboard](editing.md) | a pull request |

## Filter a dashboard and share the view

1. Open a dashboard from the **CANFAR** menu at the top of any CANFAR dashboard.
2. Set the pickers at the top. **Installation** accepts several values or **All**.
3. Set the time range. Usage has a **Window** picker instead.
4. Copy the address from the browser. It holds the pickers and the time range, so whoever
   opens it sees the same view.

The menu keeps your installations when it opens the next dashboard. It keeps the time range
too, except when you leave Usage or User.

## Ask your own question

1. Open **Explore** and pick the data source that the dashboards read.
2. Find the series in [Rollups you can query](metrics.md#rollups-you-can-query). The middle
   part of a name is the level at which the rule adds up the numbers.
   `canfar:user:cpu_used_cores` has one series for each user.
3. Filter on `installation`. Without the filter, the query adds up all installations:

	```promql
	topk(10, canfar:user:cpu_used_cores{installation="canfar-skaha-prod"})
	```

To get core-hours or an efficiency, copy the queries in
[Turn a rollup into hours](metrics.md#turn-a-rollup-into-hours) and
[Calculate efficiency](metrics.md#calculate-efficiency).

## Make your own copy

Do not save changes to a dashboard in the **CANFAR Science Platform** folder. Grafana
accepts the save, and the next upgrade of the chart overwrites it.

1. Open the dashboard and save it as a copy, with your own title, in a folder of your own.
2. In the copy's settings, remove the `canfar` tag. The **CANFAR** menu lists every dashboard
   with that tag, so a copy that keeps it appears in everyone's menu.
3. Change the copy.

Upgrades do not touch the copy. It also gets no fixes, so it can break when a rollup is
renamed. If other people start to use it, [add it to this repository](editing.md#add-a-dashboard).

## Change the installation's settings

These values change the dashboards for everyone. Set them on the chart, or under
`grafanaDashboards` when the Skaha chart installs it. The
[chart README](../helm/README.md) lists every value and its default.

| To | Set |
|---|---|
| add, remove or rename an installation in the picker | `installations` |
| link a session to its logs in Skaha | `installations.<id>.skaha` |
| choose the namespace that holds the dashboard ConfigMaps | `namespace`, and `namespaceCreate` if the chart must create it |
| match a Grafana sidecar that selects on another label | `sidecarLabel`, `sidecarLabelValue` |
| use data sources with other uids | `datasourceUid`, `lokiDatasourceUid` |
| choose the Grafana folder | `folder` |
| install a second set beside the first | `dev` |
| load the recording rules | `rules.enabled`, then `rules.labels` for the Prometheus Operator or `rules.mimirAddress` for Mimir |
| match how your Prometheus names OpenTelemetry metrics | `utf8MetricNames` |

The render fails on a value that the chart does not know, such as a misspelled name. To apply
a change, follow [Deploy the dashboards](deploying.md).
