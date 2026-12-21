"""Every dashboard query is scoped to the installations the viewer picked.

All CANFAR installations share one Prometheus, Mimir and Grafana, so a selector that
names no installation silently sums them all. Each dashboard is exactly one of:

- installation-scoped: it has the ``$installation`` variable, and every selector carries
  ``namespace=~"$namespace"`` / ``"$system_namespace"``, ``job=~"$installation/<service>"``,
  ``installation=~"$installation"``, the Metrics API's ``"k8s.namespace.name"`` or Traefik's
  ``service=~"($system_namespace)-..."``. Skaha's OpenTelemetry series carry no namespace, so
  a ``job=~"(.+/)?<service>"`` selector counts as scoped when its query joins target_info's
  pod to ``kube_pod_info{namespace=~"$system_namespace"}``;
- tagged ``shared``: cluster-wide, and it references none of those variables.

Probe series are pushed once per run, so they are read only through a range function.

Selectors come from a regex scan, not a PromQL parser:

- ``${var}`` and ``${var:fmt}`` are normalised to ``$var`` first;
- ``by``/``without``/``on``/``ignoring``/``group_left``/``group_right`` lists, offsets,
  ``@`` modifiers and ``[..]`` ranges are blanked, as are strings outside braces, so a
  metric named only inside a ``label_replace`` argument is invisible;
- any other identifier not followed by ``(`` is a selector;
- "ranged" means directly followed by ``[``, so a selector inside a subquery
  ``( ... )[5m:1m]`` is not ranged;
- for ``label_values(X, label)`` only ``X`` is scanned.
"""

from __future__ import annotations

import json
import re
from collections import Counter
from collections.abc import Iterator
from pathlib import Path
from typing import Any

import pytest
import yaml

DASHBOARDS = Path(__file__).parents[2] / "dashboards" / "grafana"
PATHS = sorted(DASHBOARDS.glob("*.json"))
TEMPLATE = DASHBOARDS.parent / "docs" / "template.json"  # the file a new dashboard starts from
SCOPE_VARIABLES = re.compile(r"\$\{?(installation|namespace|system_namespace)\b")
SCOPE = re.compile(
    r'(?<![a-z_])(?:exported_)?namespace=~"\$(?:system_)?namespace"'
    r'|(?<![a-z_])job=~"\$installation/[a-z0-9-]+"'
    r'|(?<![a-z_])installation=~"\$installation"'
    r'|"k8s\.namespace\.name"=~"\$system_namespace"'
    r'|(?<![a-z_])service=~"\(\$system_namespace\)-[^"]*"'
)
OTLP_JOB = re.compile(r'job=~"\(\.\+/\)\?[a-z0-9-]+"')
POD_JOIN = re.compile(
    r'on \(pod\) group_left \(\) max by \(pod\) \(kube_pod_info\{namespace=~"\$system_namespace"\}\)'
)
PROBE = re.compile(r'job=~"[^"]*/perfpulse"')
UNSCOPED_OK = {"canfar_installation_info"}
KEYWORDS = {
    "by", "without", "on", "ignoring", "group_left", "group_right", "bool", "and", "or",
    "unless", "offset", "inf", "nan", "Inf", "NaN", "e",
}  # fmt: skip
_TOKEN = re.compile(
    r"(\$\{[^}]*\}|\$\w+)|([A-Za-z_:][\w:]*)?\s*(\{[^}]*\})|([A-Za-z_:][\w:]*)|(\d[\w.]*)"
)


def _blank(match: re.Match[str]) -> str:
    return " " * len(match.group(0))


def _blank_strings_outside_braces(expr: str) -> str:
    out, depth, i = [], 0, 0
    while i < len(expr):
        char = expr[i]
        depth += {"{": 1, "}": -1}.get(char, 0)
        if char == '"' and depth == 0:
            end = expr.index('"', i + 1)
            out.append(" " * (end - i + 1))
            i = end + 1
            continue
        out.append(char)
        i += 1
    return "".join(out)


def selectors(expr: str) -> Iterator[tuple[str, str, bool]]:
    """Yield (metric, matchers, ranged) for every vector selector in expr."""
    expr = re.sub(r"\$\{(\w+)(?::\w+)?\}", r"$\1", expr)
    label_values = re.fullmatch(r"\s*label_values\((.*)\)\s*", expr, re.S)
    if label_values:
        series = re.match(r"(.*),\s*[A-Za-z_][\w.]*\s*$", label_values.group(1), re.S)
        if not series:
            yield ("<label_values>", "", False)
            return
        expr = series.group(1)
    s = re.sub(r"\[[^\]]*\]", lambda m: "[" + " " * (len(m.group(0)) - 1), expr)
    s = re.sub(r"\b(by|without|on|ignoring|group_left|group_right)\s*\([^)]*\)", _blank, s)
    s = re.sub(r"\boffset\s+-?[\w$]+", _blank, s)
    s = re.sub(r"@\s*(start|end)\(\)|@\s*[\d.]+", _blank, s)
    s = _blank_strings_outside_braces(s)
    for m in _TOKEN.finditer(s):
        if m.group(1) or m.group(5):
            continue
        ranged = s[m.end() :].lstrip().startswith("[")
        if m.group(3) is not None:
            name, body = m.group(2), m.group(3)
            if not name or name in KEYWORDS:
                quoted = re.match(r'\{\s*"([^"]+)"', body) or re.search(r'__name__="([^"]+)"', body)
                name = quoted.group(1) if quoted else "<anonymous>"
            yield (name, body, ranged)
        elif m.group(4) not in KEYWORDS and not s[m.end() :].lstrip().startswith("("):
            yield (m.group(4), "", ranged)


def _panels(items: list[dict[str, Any]]) -> Iterator[dict[str, Any]]:
    for item in items:
        yield item
        yield from _panels(item.get("panels", []))


def queries(dashboard: dict[str, Any]) -> Iterator[tuple[int | None, str, str]]:
    """Yield (panel id or None, where, PromQL) for every Prometheus target and variable."""
    for panel in _panels(dashboard.get("panels", [])):
        for target in panel.get("targets", []):
            if (target.get("datasource") or {}).get("type") == "loki":
                continue
            if target.get("expr"):
                where = f"panel {panel.get('id')} {target.get('refId')}"
                yield panel.get("id"), where, target["expr"]
    for variable in dashboard.get("templating", {}).get("list", []):
        query = variable.get("query") if variable.get("type") == "query" else None
        if isinstance(query, dict):
            query = query.get("query")
        if isinstance(query, str) and query:
            yield None, f"variable {variable['name']}", query


def _load(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text(encoding="utf-8"))


def _is_shared(dashboard: dict[str, Any]) -> bool:
    return "shared" in (dashboard.get("tags") or [])


def _unscoped(path: Path) -> list[tuple[int | None, str, str]]:
    return [
        (panel, where, f"{metric}{body[:90]}")
        for panel, where, expr in queries(_load(path))
        for metric, body, _ in selectors(expr)
        if metric not in UNSCOPED_OK
        and not SCOPE.search(body)
        and not (OTLP_JOB.search(body) and POD_JOIN.search(expr))
    ]


@pytest.mark.parametrize(
    ("expr", "expected"),
    [
        (
            'sum by ("http.route") (rate({"http.server.request.duration_seconds_count",'
            'job=~"${installation:regex}/skaha-controller"}[$__rate_interval]))',
            [
                (
                    "http.server.request.duration_seconds_count",
                    '{"http.server.request.duration_seconds_count",'
                    'job=~"$installation/skaha-controller"}',
                    True,
                )
            ],
        ),
        (
            'label_replace(up{job="x"}, "a", "$1", "b", "(.*)")'
            " * on (pod) group_left (node) kube_pod_info",
            [("up", '{job="x"}', False), ("kube_pod_info", "", False)],
        ),
        ("label_values(kube_pod_info, namespace)", [("kube_pod_info", "", False)]),
        ("label_values(namespace)", [("<label_values>", "", False)]),
        ("sum(x offset 1d) / 1e3 * $scrape", [("x", "", False)]),
    ],
)
def test_selector_scan(expr: str, expected: list[tuple[str, str, bool]]) -> None:
    assert [(m, re.sub(r"\s+", "", b), r) for m, b, r in selectors(expr)] == [
        (m, re.sub(r"\s+", "", b), r) for m, b, r in expected
    ]


def test_dashboards_present() -> None:
    assert len(PATHS) >= 7


def test_uids_are_unique() -> None:
    uids = Counter(_load(path).get("uid") for path in PATHS)
    assert not [uid for uid, count in uids.items() if count > 1]


@pytest.mark.parametrize("path", PATHS, ids=[p.name for p in PATHS])
def test_dashboard_is_scoped_or_shared(path: Path) -> None:
    dashboard = _load(path)
    names = {v["name"] for v in dashboard.get("templating", {}).get("list", [])}
    shared = _is_shared(dashboard)
    assert shared != ("installation" in names), (
        f"{path.name}: tag it shared or give it the $installation variable, not both"
    )
    if shared:
        used = [where for _, where, expr in queries(dashboard) if SCOPE_VARIABLES.search(expr)]
        assert not used, f"{path.name}: shared dashboard uses a scope variable in {used}"


@pytest.mark.parametrize(
    "path", [p for p in PATHS if not _is_shared(_load(p))], ids=lambda p: p.name
)
def test_selectors_are_scoped(path: Path) -> None:
    unscoped = [(where, sel) for _, where, sel in _unscoped(path)]
    assert not unscoped, f"{path.name}: unscoped selectors {unscoped}"


@pytest.mark.parametrize("path", PATHS, ids=[p.name for p in PATHS])
def test_every_panel_reads_mimir(path: Path) -> None:
    # The Mimir uid that the chart substitutes, or Grafana's own annotations.
    found: set[str] = set()

    def walk(node: Any) -> None:
        if isinstance(node, dict):
            if "datasource" in node:  # a string or null would slip past a dict-only check
                found.add(json.dumps(node["datasource"], sort_keys=True))
            for value in node.values():
                walk(value)
        elif isinstance(node, list):
            for value in node:
                walk(value)

    walk(_load(path))
    if path.name == "drilldown.json":  # the session logs panel
        found.discard(json.dumps({"type": "loki", "uid": "__CANFAR_LOKI_UID__"}, sort_keys=True))
    assert found <= {
        json.dumps({"type": "prometheus", "uid": "__CANFAR_DS_UID__"}, sort_keys=True),
        json.dumps({"type": "grafana", "uid": "-- Grafana --"}, sort_keys=True),
    }, f"{path.name}: {found}"


def test_home_reads_only_installation() -> None:
    # Home's first row repeats per installation, so its queries may use no other variable.
    used: set[str] = set()
    repeated = False
    for panel in _load(DASHBOARDS / "home.json")["panels"]:
        if panel["type"] == "row":
            repeated = bool(panel.get("repeat"))
        elif repeated:
            used |= {
                name
                for target in panel.get("targets", [])
                for name in re.findall(r"\$\{?(\w+)", target.get("expr", ""))
                if not name.startswith("__") and not name.isdigit()
            }
    assert used == {"installation"}


@pytest.mark.parametrize("path", PATHS, ids=[p.name for p in PATHS])
def test_variables_are_defined(path: Path) -> None:
    dashboard = _load(path)
    defined = {v["name"] for v in dashboard.get("templating", {}).get("list", [])}
    used = {
        name
        for _, _, expr in queries(dashboard)
        for name in re.findall(r"\$\{?(\w+)", expr)
        if not name.startswith("__") and not name.isdigit()
    }
    assert used <= defined, f"{path.name}: undefined variables {sorted(used - defined)}"


def test_dashboards_read_recorded_series() -> None:
    rules = yaml.safe_load((DASHBOARDS.parent / "mimir" / "rules.yaml").read_text(encoding="utf-8"))
    recorded = {rule["record"] for group in rules["groups"] for rule in group["rules"]}
    read = {
        (path.name, metric)
        for path in PATHS
        for _, _, expr in queries(_load(path))
        for metric, _, _ in selectors(expr)
        if metric.startswith("canfar:")
    }
    assert read, "no dashboard reads a canfar:* recording rule"
    assert not {r for r in read if r[1] not in recorded}, "dashboards read unrecorded series"


@pytest.mark.parametrize("path", PATHS, ids=[p.name for p in PATHS])
def test_probe_series_are_range_reads(path: Path) -> None:
    bare = [
        f"{where}: {metric}"
        for _, where, expr in queries(_load(path))
        for metric, body, ranged in selectors(expr)
        if PROBE.search(body) and not ranged
    ]
    assert not bare, f"{path.name}: probe series read without a range: {bare}"


def test_rule_groups_fit_the_ruler_limit() -> None:
    """The Mimir ruler by default rejects a group of more than 20 rules."""
    rules = yaml.safe_load((DASHBOARDS.parent / "mimir" / "rules.yaml").read_text(encoding="utf-8"))
    assert {g["name"]: len(g["rules"]) for g in rules["groups"] if len(g["rules"]) > 20} == {}


def test_usage_integrates_one_minute_rollups() -> None:
    """Usage turns a sum of samples into hours by dividing by 60, so its rollups run every minute."""
    usage = (DASHBOARDS / "usage.json").read_text(encoding="utf-8")
    read = set(re.findall(r"sum_over_time\((canfar:[a-z0-9_:]+)", usage))
    rules = yaml.safe_load((DASHBOARDS.parent / "mimir" / "rules.yaml").read_text(encoding="utf-8"))
    interval = {r["record"]: g["interval"] for g in rules["groups"] for r in g["rules"]}
    assert read
    assert {name: interval[name] for name in read if interval[name] != "1m"} == {}


def test_gpu_efficiency_divides_by_measured_gpus() -> None:
    """gpu_requested has older history than gpu_used, so dividing by it understates use."""
    wrong = [
        f"{path.name} {where}"
        for path in PATHS
        for _, where, expr in queries(_load(path))
        if re.search(r"gpu_used\b[^/]*/[^/]*gpu_requested", expr.split(" topk(")[0])
    ]
    assert not wrong, f"divide by gpu_measured: {wrong}"


# Dashboards that aggregate sessions read only recorded series: the per-Pod join to Pod
# labels runs once a minute in the ruler, not on every panel load. Job times are banned too:
# a finished Job is deleted within a day, so counting them misses most sessions.
ROLLUP_ONLY = {"home.json", "sessions.json", "usage.json", "user.json"}
RAW_SESSION_SERIES = re.compile(
    r"^(kube_pod_labels|container_\w+|kube_job_created|kube_job_status_completion_time)$"
)


@pytest.mark.parametrize("name", sorted(ROLLUP_ONLY))
def test_session_dashboards_read_rollups(name: str) -> None:
    raw = sorted(
        {
            f"{where}: {metric}"
            for _, where, expr in queries(_load(DASHBOARDS / name))
            for metric, _, _ in selectors(expr)
            if RAW_SESSION_SERIES.match(metric)
        }
    )
    assert not raw, f"{name}: read a canfar:* rollup instead of {raw}"


@pytest.mark.parametrize("path", PATHS, ids=[p.name for p in PATHS])
def test_installation_picker_accepts_all(path: Path) -> None:
    """Links pass ``var-installation=$__all``; a picker without All then matches nothing."""
    picker = [v for v in _load(path)["templating"]["list"] if v["name"] == "installation"]
    if picker:
        assert picker[0].get("includeAll") and picker[0].get("multi"), (
            f"{path.name}: the installation picker must allow All and several values"
        )


@pytest.mark.parametrize("path", PATHS, ids=[p.name for p in PATHS])
def test_links_pass_every_picked_installation(path: Path) -> None:
    """Grafana writes several values as ``{a,b}`` unless a link uses ``:queryparam``."""
    links = [url for url in _strings(_load(path), "url") if "/explore?" not in url]
    bad = [url for url in links if re.search(r"\$installation\b|\$\{installation\}", url)]
    assert not bad, f"{path.name}: use ${{installation:queryparam}} in {bad}"


def _strings(node: object, key: str) -> list[str]:
    if isinstance(node, dict):
        own = [v for k, v in node.items() if k == key and isinstance(v, str)]
        return own + [u for v in node.values() for u in _strings(v, key)]
    if isinstance(node, list):
        return [u for v in node for u in _strings(v, key)]
    return []


def test_docs_list_every_rollup() -> None:
    """``docs/metrics.md`` names exactly the ``canfar:*`` series that the rules record."""
    root = DASHBOARDS.parent
    rules = yaml.safe_load((root / "mimir" / "rules.yaml").read_text(encoding="utf-8"))
    recorded = {rule["record"] for group in rules["groups"] for rule in group["rules"]}
    doc = (root / "docs" / "metrics.md").read_text(encoding="utf-8")
    dims = ("kind", "user", "community", "cluster_queue")
    listed = {
        name.replace("<dim>", dim)
        for name in re.findall(r"canfar:[a-z_]+:[a-z_0-9:]+|canfar:<dim>:[a-z_0-9:]+", doc)
        for dim in (dims if "<dim>" in name else ("",))
    }
    assert listed == recorded


@pytest.mark.parametrize("path", [*PATHS, TEMPLATE], ids=lambda p: p.name)
def test_dashboard_follows_the_conventions(path: Path) -> None:
    """The chart's dev suffix, the links between dashboards and the docs rely on these."""
    dashboard = _load(path)
    # The chart adds the dev suffix to uids of this form only, so no digits.
    assert re.fullmatch(r"[a-z]+(-[a-z]+)*", path.stem)
    assert dashboard["uid"] == f"canfar-{path.stem}"
    assert "canfar" in dashboard["tags"], "the CANFAR menu lists dashboards by this tag"
    assert {link["title"] for link in dashboard["links"]} >= {"Home", "CANFAR"}

    panels = list(_panels(dashboard["panels"]))
    ids = Counter(panel["id"] for panel in panels)
    assert not [i for i, count in ids.items() if count > 1], "duplicate panel ids"
    for panel in panels:
        if panel["type"] in {"row", "text"}:
            continue
        where = f"{path.name}: panel {panel['id']} {panel['title']}"
        assert panel.get("description"), f"{where} has no description"
        if panel["type"] != "logs":
            assert panel["fieldConfig"]["defaults"].get("unit"), f"{where} has no unit"

    for items in [dashboard["panels"], *(p["panels"] for p in panels if p.get("panels"))]:
        grids = [(panel["id"], panel["gridPos"]) for panel in items]
        overlaps = [
            (i, j)
            for n, (i, a) in enumerate(grids)
            for j, b in grids[n + 1 :]
            if a["x"] < b["x"] + b["w"]
            and b["x"] < a["x"] + a["w"]
            and a["y"] < b["y"] + b["h"]
            and b["y"] < a["y"] + a["h"]
        ]
        assert not overlaps, f"{path.name}: overlapping panels {overlaps}"


@pytest.mark.parametrize("path", [*PATHS, TEMPLATE], ids=lambda p: p.name)
def test_every_variable_is_used(path: Path) -> None:
    dashboard = _load(path)
    body = json.dumps({k: v for k, v in dashboard.items() if k != "templating"})
    variables = dashboard["templating"]["list"]
    unused = [
        v["name"]
        for v in variables
        if not re.search(
            rf"\$\{{?{v['name']}\b", body + json.dumps([o for o in variables if o is not v])
        )
    ]
    assert not unused, f"{path.name}: remove the variables {unused}"


def test_template_passes_the_query_checks() -> None:
    test_dashboard_is_scoped_or_shared(TEMPLATE)
    test_selectors_are_scoped(TEMPLATE)
    test_every_panel_reads_mimir(TEMPLATE)
    test_variables_are_defined(TEMPLATE)
    test_installation_picker_accepts_all(TEMPLATE)


def test_docs_list_every_dashboard() -> None:
    uids = {f"canfar-{path.stem}" for path in PATHS}
    for name, heading in (
        ("README.md", "## The dashboards"),
        ("metrics.md", "## Which dashboard reads what"),
    ):
        doc = (DASHBOARDS.parent / "docs" / name).read_text(encoding="utf-8")
        table = doc.split(f"\n{heading}\n")[1].split("\n## ")[0]
        assert set(re.findall(r"^\|[^|]+\| `([^`]+)` \|", table, re.M)) == uids, name
