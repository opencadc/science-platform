# Dashboards agent instructions

## Scope

- `grafana/`: one JSON file per dashboard. The chart installs every file in this folder.
- `mimir/rules.yaml`: the recording rules that write the `canfar:*` series.
- `helm/`: the `dashboards` chart. `helm/grafana` and `helm/mimir` are links to the two
  entries above, so edit the originals.
- `docs/`: start with [`docs/README.md`](docs/README.md). `docs/metrics.md` is the
  reference for series names.
- The tests are in `../metrics/tests/test_dashboard_scope.py`,
  `../metrics/tests/test_dashboard_contract.py` and `helm/tests/test-render.sh`.

## Pick the task

| Task | Follow |
|---|---|
| add or change a panel | [`docs/editing.md`](docs/editing.md#change-or-add-a-panel) |
| add a dashboard | [`docs/editing.md`](docs/editing.md#add-a-dashboard), from `docs/template.json` |
| add a `canfar:*` series | [`docs/editing.md`](docs/editing.md#add-a-recording-rule) |
| show something that no series holds | [`docs/editing.md`](docs/editing.md#bring-in-a-new-measurement) |
| change where or how the dashboards install | [`docs/deploying.md`](docs/deploying.md) |
| answer "can I see X?" | [`docs/customizing.md`](docs/customizing.md) |

## Rules

- Look up a series in `docs/metrics.md` before you query it. Do not guess a name. A wrong
  name returns no data and no error.
- Filter every query by installation, unless the dashboard has the `shared` tag.
- Read `canfar:*` series for anything about sessions. Do not join `container_*` to
  `kube_pod_labels` in a panel.
- Divide `gpu_used` by `gpu_measured`, never by `gpu_requested`.
- Keep `__CANFAR_DS_UID__` and `__CANFAR_LOKI_UID__` in the JSON. The chart replaces them.
- Keep each file's JSON indentation and escaping, so that the diff shows only your change.
- Do not edit a dashboard in the **CANFAR Science Platform** folder of Grafana. The next
  upgrade overwrites it.
- Do not run `helm upgrade` or `helm uninstall`, or write to Mimir, unless the user asks.
  Give the user the command from `docs/deploying.md`.
- Do not edit the versions in `helm/Chart.yaml`. Release Please sets them from the commit
  type. Use `feat` or `fix` for a change that must be released. See
  [`docs/editing.md`](docs/editing.md#release-a-change).
- Do not put a session ID, a username or a token in a commit, a screenshot or an issue.

## Validate

From the repository root:

```bash
(cd metrics && uv run pytest tests/test_dashboard_scope.py tests/test_dashboard_contract.py)
bash dashboards/helm/tests/test-render.sh
```

If you changed `helm/values.yaml`, also change `helm/values.schema.json` and run `helm-docs`
in `dashboards/helm`. Before a commit, run `pre-commit run --all-files`.

The tests do not run the queries. Say so in your report, unless you ran each new query on
live data and looked at the panel in a dev set.
