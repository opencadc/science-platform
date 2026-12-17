# Edit a dashboard

The dashboards are plain Grafana JSON in [`../grafana`](../grafana). The recording rules
are in [`../mimir/rules.yaml`](../mimir/rules.yaml).

## Change a dashboard

1. Install a dev set as described in [Deploy the dashboards](deploying.md#run-a-dev-set-beside-the-live-one).
2. Edit the JSON under `grafana/`, or edit the dev copy in the Grafana UI and export it over
   the file. If you export, put back the placeholders listed in [Render-time
   placeholders](metrics.md#render-time-placeholders), and remove the `-dev` suffix from uids
   and links.
3. Run the checks:

	```bash
	cd metrics
	uv run pytest tests/test_dashboard_scope.py tests/test_dashboard_contract.py
	cd ..
	bash dashboards/helm/tests/test-render.sh
	```

4. Upgrade the dev set and look at the changed panels.
5. If you changed chart values or their comments, run `helm-docs` in `dashboards/helm`.

To load a file straight into Grafana without Helm, replace the placeholders by hand.
Otherwise the panels load and show nothing.

## Add a recording rule

1. Add the rule to a group in [`../mimir/rules.yaml`](../mimir/rules.yaml). Join it to
   `canfar_installation_info`, or build it from a `canfar:session:*` series, so the output
   carries `installation`.
2. Keep each group at 20 rules or fewer. The Mimir ruler on keel-prod rejects a larger
   group.
3. Name it `canfar:<level>:<what>`. The level is `session`, `job`, `user`, `kind`,
   `community`, `cluster_queue` or `installation`.
4. List it in [Rollups you can query](metrics.md#rollups-you-can-query) with its source,
   calculation and interval. CI fails when a rollup is missing from that page.

A rule has no history before it is first synced. A panel that reads a new rule is empty for
any time before that.

## What CI checks

`metrics/tests/test_dashboard_scope.py` fails when:

- two dashboards share a uid;
- a selector on an installation-scoped dashboard has no scope, or a dashboard is both
  scoped and tagged `shared`;
- a probe series is read without a range function;
- a query uses a variable that its dashboard does not define;
- a query in Home's repeated installation row uses a variable other than `$installation`;
- a dashboard reads a `canfar:*` series that `mimir/rules.yaml` does not record;
- a rollup in `mimir/rules.yaml` is missing from `docs/metrics.md`, or the page lists one that
  no rule records;
- a rule group has more than 20 rules;
- Home, Sessions, Usage or User reads `kube_pod_labels`, a `container_*` series, or a Job's
  creation or completion time;
- a panel divides `gpu_used` by `gpu_requested`;
- a panel reads a data source other than Mimir, except the logs on Session Drilldown;
- an installation picker does not allow All and several values, or a link between dashboards
  passes several installations as one value.

`metrics/tests/test_dashboard_contract.py` fails when a dashboard reads a Metrics API
series or label that the service does not export.

`dashboards/helm/tests/test-render.sh` renders the live set and the dev set and checks
their uids, folders and rule namespaces. It also checks that invalid values fail the
render: a namespace claimed twice, a missing `rules.mimirAddress`, and rules without
installations.

## Rules for queries

- **Read a rollup, not raw series.** A panel that aggregates sessions reads `canfar:*`
  series. If no rollup has the dimension you need, add a label to `canfar:session:info` or
  a new aggregate in `mimir/rules.yaml`. Do not join `container_*` to `kube_pod_labels` in
  a panel. That join reads every container and every Pod label on each load.
- **Gate session queries on `label_canfar_net_username`, not on `label_canfar_net_id`.** A
  username is the label that every deployment allowlists first. An earlier version gated
  on the session id and emptied every session panel. Drilldown groups by `pod` for the same
  reason.
- **Read only the Mimir data source.** There is no data source picker. The rollups exist only
  in Mimir. The log panels on Session Drilldown read Loki.
- **Count running Pods for usage and efficiency.** Pending and finished Pods hold no working
  set and pull every ratio toward zero. Requests on Cluster are also limited to Pending and
  Running Pods.
- **Use `$__rate_interval` in rates,** never `$__interval` or a fixed `[5m]`. Recording
  rules are the exception: they use `[5m]`.
- **Read probe series through a range function** whose window is longer than the probe's
  schedule.
- **Show node names as Kubernetes reports them.** A `label_replace` that shortens them
  leaves the label unset where the pattern does not match, and the row renders blank.
- **Guard a ratio's denominator with `> 0`, not `clamp_min(..., 1)`.** A clamp turns "no
  traffic" into a real 0%. Clamping to 1 also rewrites every denominator below 1. One disk
  that did 0.05 operations a second had its latency multiplied by its rate.
- **Keep labels on a zero fallback.** `or vector(0)` has no labels, so dividing it by a
  per-route series matches nothing. Use `total * 0` instead.
- **Put `or vector(0)` inside a subquery that you later average.** `avg_over_time` averages
  only the samples that exist. On one deployment a 7-day window had samples for 1228 of
  2016 steps, and the waste figure came out 64% too high.
- **Set `allValue` only where the metric name already limits the scope.** `target_info`
  comes from every OTLP service, so `allValue: ".*"` made the Replicas panels count every
  service on the cluster.
- **Set `"instant": true` on a stat whose window is `$__range`.** Otherwise Grafana runs a
  range query to show one number.
- **Prefer a recording rule to a `max_over_time(...[$__range:5m])` subquery.** Only User has
  these subqueries, and each one reads the series of a single user.
- **Quote OTLP names that keep their dots:** `{"jvm.memory.used_bytes"}`,
  `sum by ("http.route") (...)`. An unquoted name matches nothing and raises no error.

## Rules for panels

- Give every panel a unit, thresholds, and a description that says what to conclude from
  it.
- Use `noValue` and a neutral base colour on Home stats, so a probe that is not installed
  reads "not measured" instead of a green zero.
- Open Cluster, Health and Home at 24 hours, and Sessions, Drilldown and Platform Services
  at 6 hours. An hourly grid needs enough columns to show a pattern.
- Copy the generic OTLP row when you add an instrumented service. Change the scope and the
  metric names, and keep the panel titles. The row header tells the panels apart.
