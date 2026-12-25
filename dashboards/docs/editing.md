# Add or change a dashboard

The dashboards are plain Grafana JSON in [`../grafana`](../grafana). The recording rules
are in [`../mimir/rules.yaml`](../mimir/rules.yaml). To change only what you see yourself,
read [Fit the dashboards to your needs](customizing.md) instead.

## Choose where the number goes

1. Look for the number on an existing dashboard. Each one answers one question, listed in
   [The dashboards](README.md#the-dashboards). If the number is there, link to it.
2. If the number helps to answer one of those questions, [add a panel](#change-or-add-a-panel)
   to that dashboard.
3. If it answers a new question, [add a dashboard](#add-a-dashboard).
4. If no series holds the number, [bring in the measurement](#bring-in-a-new-measurement)
   first.

## Change or add a panel

1. Install a dev set as described in
   [Deploy the dashboards](deploying.md#run-a-dev-set-beside-the-live-one).
2. Edit the JSON under `grafana/`, or edit the dev copy in the Grafana UI and export it over
   the file. If you export, put back the placeholders listed in [Render-time
   placeholders](metrics.md#render-time-placeholders), and remove the `-dev` suffix from uids,
   links and tags.
3. For a new panel, copy a panel of the same type. Give the copy a new `id`, a free place in
   `gridPos`, a `title`, a `description` and a `unit`. Grafana's grid is 24 columns wide.
4. Write the query as [Rules for queries](#rules-for-queries) says.
5. Run the checks from the repository root:

	```bash
	(cd metrics && uv run pytest tests/test_dashboard_scope.py tests/test_dashboard_contract.py)
	bash dashboards/helm/tests/test-render.sh
	```

6. Upgrade the dev set and look at the changed panels with one installation picked, then
   with **All**.
7. If the dashboard now reads another kind of series, update [Which dashboard reads
   what](metrics.md#which-dashboard-reads-what).
8. If you changed chart values or their comments, run `helm-docs` in `dashboards/helm`.

To load a file straight into Grafana without Helm, replace the placeholders by hand.
Otherwise the panels load and show nothing.

## Add a dashboard

1. Copy [`template.json`](template.json). Use lowercase letters and hyphens in the file name:

	```bash
	cp dashboards/docs/template.json dashboards/grafana/storage-health.json
	```

2. Set `uid` to `canfar-` and the file name without `.json`. For this file the uid is
   `canfar-storage-health`. Set `title` and `description` too.
3. Keep the `canfar` tag, both links and the `installation` picker. The tag puts the
   dashboard in the **CANFAR** menu.
4. If the dashboard describes hardware that every installation shares, remove the
   `installation` picker and add the `shared` tag.
5. Replace the two sample panels, as described in [Change or add a
   panel](#change-or-add-a-panel).
6. Add a row to [The dashboards](README.md#the-dashboards) and to [Which dashboard reads
   what](metrics.md#which-dashboard-reads-what). CI fails without both.

The chart installs every file in `grafana/`, so it needs no change.

## Bring in a new measurement

Find the first line that describes the measurement:

- **The data source already has the series.** Read it in the panel. If it describes sessions,
  add a [recording rule](#add-a-recording-rule) and read the rule's output.
- **Skaha or the Metrics API knows the value.** Add an OpenTelemetry metric to that service.
  A Metrics API metric must also pass `test_dashboard_contract.py`.
- **A user would notice the value, such as how long a copy to `/arc` takes.** Write a probe
  in `opencadc/perfpulse`. [Probe series](metrics.md#probe-series) explains the names.
- **Nothing measures the value yet.** It needs a new exporter, which the administrators of
  the monitoring stack install.

Then list the series in [Metrics the dashboards read](metrics.md).

## Add a recording rule

1. Add the rule to a group in [`../mimir/rules.yaml`](../mimir/rules.yaml). Join it to
   `canfar_installation_info`, or build it from a `canfar:session:*` series, so the output
   carries `installation`.
2. Keep each group at 20 rules or fewer. The Mimir ruler rejects a larger group.
3. Name it `canfar:<level>:<what>`. The level is `session`, `job`, `user`, `kind`,
   `community`, `cluster_queue` or `installation`.
4. List it in [Rollups you can query](metrics.md#rollups-you-can-query) with its source,
   calculation and interval. CI fails when a rollup is missing from that page.

A rule has no history before it is first synced. A panel that reads a new rule is empty for
any time before that.

## What CI checks

`metrics/tests/test_dashboard_scope.py` fails in any of these cases:

- two dashboards share a uid
- a selector on an installation-scoped dashboard has no scope, or a dashboard is both
  scoped and tagged `shared`
- a query reads a probe series without a range function
- a query uses a variable that its dashboard does not define
- a query in Home's repeated installation row uses a variable other than `$installation`
- a dashboard reads a `canfar:*` series that `mimir/rules.yaml` does not record
- a rollup in `mimir/rules.yaml` is missing from `docs/metrics.md`, or the page lists one that
  no rule records
- a rule group has more than 20 rules
- Home, Sessions, Usage or User reads `kube_pod_labels`, a `container_*` series, or a Job's
  creation or completion time
- a panel divides `gpu_used` by `gpu_requested`
- a panel reads a data source other than `__CANFAR_DS_UID__`, except the logs on Session
  Drilldown
- an installation picker does not allow All and several values, or a link between dashboards
  passes several installations as one value
- a dashboard's uid is not `canfar-` and its file name, or the dashboard lacks the `canfar`
  tag or a menu link
- a panel has no description or unit, shares its id, or overlaps another panel
- a dashboard defines a variable that nothing uses
- a dashboard is missing from the tables in `docs/README.md` or `docs/metrics.md`

`template.json` must pass the same checks. CI also runs `promtool check rules` on
`mimir/rules.yaml`.

`metrics/tests/test_dashboard_contract.py` fails when a dashboard reads a Metrics API
series or label that the service does not export.

`dashboards/helm/tests/test-render.sh` renders the live set and the dev set and checks
their uids, folders, namespaces and object names. It fails when a dashboard is too large for
`kubectl apply`. It also checks that the render fails for a namespace claimed twice, an
installation without a namespace, rules without installations, and an unknown setting. It
checks both ways to load the rules, both spellings of the OpenTelemetry names, and the notes
that Helm prints.

## Release a change

Release Please versions the dashboards on their own, apart from Skaha and the Metrics API.
The commit type decides what it does:

| Commit type | Next version |
|---|---|
| `feat`, `fix`, `perf`, `revert`, `deps`, `docs`, `refactor`, `style` | `0.1.1` to `0.1.2` |
| any type with `!`, such as `feat(dashboards)!:` | `0.1.1` to `0.2.0` |
| `chore`, `test`, `ci`, `build` | no release |

A commit that changes only `docs/` or `helm/tests/` makes no release.

1. Merge your pull request to `main`. Release Please opens or updates a pull request named
   `chore(main): release dashboards <version>`.
2. Merge that pull request. Release Please creates the tag `dashboards-v<version>` and the
   GitHub release `dashboards: v<version>`. CI then publishes the chart to
   `oci://images.opencadc.org/platform/dashboards`.

Do not change `version` or `appVersion` in `helm/Chart.yaml`. Release Please sets both.

The Skaha chart takes the dashboards from its own checkout. An installation that gets them
through the Skaha chart sees your change after the next release of that chart.

## Rules for queries

- **Read a rollup, not raw series.** A panel that aggregates sessions reads `canfar:*`
  series. If no rollup has the dimension you need, add a label to `canfar:session:info` or
  a new aggregate in `mimir/rules.yaml`. Do not join `container_*` to `kube_pod_labels` in
  a panel. That join reads every container and every Pod label on each load.
- **Gate session queries on `label_canfar_net_username`, not on `label_canfar_net_id`.** A
  username is the label that every deployment allowlists first. An earlier version gated
  on the session id and emptied every session panel. Drilldown groups by `pod` for the same
  reason.
- **Read only `__CANFAR_DS_UID__`.** There is no data source picker. The rollups exist only
  in that data source. The two log panels on Session Drilldown read Loki.
- **Count running Pods for usage and efficiency.** Pending and finished Pods hold no working
  set and pull every ratio toward zero. Requests on Cluster are also limited to Pending and
  Running Pods.
- **Use `$__rate_interval` in rates,** never `$__interval` or a fixed `[5m]`. Only
  recording rules use `[5m]`.
- **Read probe series through a range function** whose window is longer than the probe's
  schedule.
- **Show node names as Kubernetes reports them.** A `label_replace` that shortens them
  leaves the label unset where the pattern does not match. The row is then blank.
- **Guard a ratio's denominator with `> 0`, not `clamp_min(..., 1)`.** A clamp turns "no
  traffic" into a real 0%. Clamping to 1 also rewrites every denominator below 1. One disk
  that did 0.05 operations a second had its latency multiplied by its rate.
- **Keep labels on a zero fallback.** `or vector(0)` has no labels, so dividing it by a
  per-route series matches nothing. Use `total * 0` instead.
- **Put `or vector(0)` inside a subquery that you later average.** `avg_over_time` averages
  only the samples that exist. On one deployment a 7-day window had samples for 1228 of
  2016 steps, and the waste figure came out 64% too high.
- **Set `allValue` only where the metric name already limits the scope.** `target_info`
  comes from every OTLP service. With `allValue: ".*"`, the Replicas panels counted every
  service on the cluster.
- **Set `"instant": true` on a stat whose window is `$__range`.** Otherwise Grafana runs a
  range query to show one number.
- **Prefer a recording rule to a `max_over_time(...[$__range:5m])` subquery.** Only User has
  these subqueries, and each one reads the series of a single user.
- **Write OTLP names with dots and quotes:** `{"jvm.memory.used_bytes"}`,
  `sum by ("http.route") (...)`. The chart rewrites them with underscores unless
  `utf8MetricNames` is on. For a name with a new first word, such as `db.` or `jvm.`, add the
  word to `canfar-dashboards.otlpNames` in `helm/templates/_helpers.tpl`.
- **Read no metric that only one cluster has.** If a panel needs a new source, add the source
  to [What your cluster needs](requirements.md) and to `mimir/missing-metrics.promql`.

## Rules for panels

- Give every panel a unit, thresholds, and a description that says what to conclude from
  it.
- Use `noValue` and a neutral base colour on Home stats, so a probe that is not installed
  reads "not measured" instead of a green zero.
- Open Cluster, Health and Home at 24 hours, and Sessions, Drilldown and Platform Services
  at 6 hours. An hourly grid needs enough columns to show a pattern.
- Copy the generic OTLP row when you add an instrumented service. Change the scope and the
  metric names, and keep the panel titles. The row header tells the panels apart.
