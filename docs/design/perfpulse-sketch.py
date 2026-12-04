"""perfpulse: run one decorated function once and push what it returns to Prometheus over OTLP.

Type sketch for the perfpulse rewrite (opencadc/perfpulse). Bodies are ``NotImplementedError``;
``# TODO`` blocks are pseudocode. Rationale: ``observability-work-package.md``. A full prototype
of this sketch passed 65 tests (naming, failure modes, fork/deadline, OTLP payload, exit codes).

Public surface: the ``perfpulse`` decorator and the ``perfpulse <module>:<function>`` console
script. Run only through the console script: ``python -m perfpulse`` would load a second copy
of this module and the decorator marks would not match.

One process is one run of one probe and one OTLP export. Kubernetes owns schedule, deadline,
placement and history (one CronJob per probe, ``concurrencyPolicy: Forbid``). Nothing here
loops, sleeps between runs or keeps state.
"""

from __future__ import annotations

import re
from collections.abc import Callable, Mapping
from dataclasses import dataclass
from typing import Literal

__all__ = ["perfpulse"]

type Probe = Callable[[], Mapping[str, int | float]]
"""A zero-argument, synchronous function. Environment variables are its only input."""

type Series = dict[str, float]
"""Final Prometheus metric name -> value for one run. Labels never come from a probe."""

_NAME = re.compile(r"[a-z][a-z0-9]*(_[a-z0-9]+)*")
"""Function names, keys and ``<function>_<key>``; always ``fullmatch``. Nothing to escape."""

_BAD_LAST_TOKEN = frozenset(
    {"total", "count", "sum", "bucket", "created", "info"}  # Prometheus type suffixes
    | {"ms", "us", "ns", "milliseconds", "minutes", "hours", "days"}  # non-base time
    | {"kb", "mb", "gb", "tb", "kib", "mib", "gib", "tib", "percent", "pct"}  # non-base size/ratio
)
"""A key ends in a base unit (``seconds``, ``bytes``, ``ratio``, ``bytes_per_second``) or a plural noun."""

_MARK = "__perfpulse__"
"""Attribute the decorator sets; ``main`` refuses a function without it."""


def perfpulse(fn: Probe) -> Probe:
    """Mark ``fn`` as a probe and return it unchanged.

    The function name is the metric name prefix: key ``k`` becomes the gauge ``<fn>_<k>``.
    Calling the function directly (a test, a REPL) runs it with no perfpulse machinery.
    Probe modules must not start threads at import (``_supervise`` forks after importing).

    Raises:
        TypeError: ``fn`` takes any parameter (defaults included) or is ``async``.
        ValueError: the name fails ``_NAME`` or starts with ``perfpulse``.
    """
    # TODO: if inspect.signature(fn).parameters or inspect.iscoroutinefunction(fn): raise TypeError
    #       if not _NAME.fullmatch(fn.__name__) or fn.__name__.startswith("perfpulse"): raise ValueError
    #       setattr(fn, _MARK, True); return fn
    # Cross-probe name collisions (`arc` + `copy_seconds` vs `arc_copy` + `seconds`) are caught
    # in CI: a test imports every built-in probe and fails when one function name is a
    # `_`-prefix of another.
    raise NotImplementedError


@dataclass(frozen=True, slots=True)
class _Ok:
    """The probe returned a valid mapping. ``values`` keys are final metric names."""

    values: Series
    seconds: float


@dataclass(frozen=True, slots=True)
class _Failed:
    """The probe produced nothing usable. ``detail`` goes to the log, never to a label."""

    reason: Literal["raised", "timeout", "crashed", "bad_return"]
    detail: str
    seconds: float


def _validate(function: str, returned: object) -> Series:
    """Parse a probe's return value, all or nothing.

    Accepts a mapping of ``str`` to ``int | float``. Rejects any other shape, ``bool``, NaN,
    infinity, ints too large for a float, names that fail ``_NAME`` and names whose last
    token is in ``_BAD_LAST_TOKEN``.

    Raises:
        ValueError: names the first offending key. No key from this run is emitted.
    """
    raise NotImplementedError


def _supervise(fn: Probe, timeout: float, grace: float = 20.0) -> _Ok | _Failed:
    """Run ``fn`` in a forked child and always return an outcome; never raises.

    A hang or a segfault in the child is still reported by the parent. An OOM kill usually
    is not: on cgroup v2 the kernel kills every process in the container, so the failed Job
    (``kube_job_status_failed``) is the signal for that case.
    """
    # TODO:
    #   ctx = multiprocessing.get_context("fork")      # explicit: macOS defaults to spawn, 3.14 Linux to forkserver
    #   reader, writer = ctx.Pipe(duplex=False)
    #   block SIGTERM (pthread_sigmask) across child.start(); then writer.close() in the parent,
    #     or EOF never arrives and a crash looks like a timeout
    #   child:  install SIGTERM -> raise _Deadline(BaseException), reset SIGINT, unblock; so a
    #           probe's `except Exception` cannot swallow it and every `finally` unwinds
    #           send _validate(fn.__name__, fn()) or ("raised" | "bad_return", detail);
    #           keep the handler armed while sending
    #   parent: own SIGTERM handler (pod deletion; Kubernetes signals only PID 1) ends the wait
    #           wait `timeout` -> child.terminate(); wait `grace` -> child.kill()
    #           the parent decides "timeout" (a probe that swallows BaseException never reports)
    #           EOF with no message -> ("crashed", exit code)
    #   the parent measures `seconds` around the child, so every outcome has a duration
    raise NotImplementedError


def _series(outcome: _Ok | _Failed) -> Series:
    """Map one outcome to what Prometheus stores. Pure: this is the whole naming contract.

    ``_Ok``:     every value, ``perfpulse_probe_success`` 1, ``perfpulse_probe_duration_seconds``.
    ``_Failed``: ``perfpulse_probe_success`` 0 and ``perfpulse_probe_duration_seconds`` only.
    Freshness is not a metric: kube-state-metrics' CronJob last-success time covers it
    without depending on OTLP.
    """
    raise NotImplementedError


def _push(series: Series, *, installation: str, probe: str, node: str | None) -> bool:
    """Export ``series`` once as unitless OTLP gauges; return whether Prometheus accepted them.

    The resource is exactly ``service.namespace=<installation>``, ``service.name=perfpulse``,
    ``service.instance.id=<probe>``, built with ``Resource(...)`` rather than
    ``Resource.create``, so no ``telemetry.sdk.*`` or ``OTEL_RESOURCE_ATTRIBUTES`` reach the
    receiver. Prometheus stores ``job="<installation>/perfpulse"``, ``instance=<probe>`` and,
    with only identifying attributes, writes no ``target_info``. Node probes add a ``node``
    point attribute, which keeps one writer per series. Points are stamped at collection, at
    the end of the run; a skewed clock gets a non-retryable 400.
    """
    # TODO:
    #   reader = InMemoryMetricReader()
    #   meter = MeterProvider(resource=Resource({...}), metric_readers=[reader]).get_meter("perfpulse")
    #   for name, value in series.items(): meter.create_gauge(name).set(value, {"node": node} if node else {})
    #   try: return OTLPMetricExporter().export(reader.get_metrics_data()) is MetricExportResult.SUCCESS
    #   except Exception: return False
    #   export() directly: MeterProvider.force_flush() returns True even when the push failed (SDK 1.41)
    raise NotImplementedError


def main(argv: list[str] | None = None) -> int:
    """Run ``perfpulse <module>:<function> [--dry-run]``.

    Environment (set by the chart): ``PERFPULSE_INSTALLATION`` (required unless ``--dry-run``),
    ``PERFPULSE_PROBE`` (the values key, e.g. ``spawn-notebook``; default the function name),
    ``PERFPULSE_TIMEOUT`` (seconds, default 300), ``PERFPULSE_NODE`` (node probes),
    ``OTEL_EXPORTER_OTLP_ENDPOINT``, ``OTEL_EXPORTER_OTLP_TIMEOUT`` (push retries, default 10 s).
    The chart sets ``terminationGracePeriodSeconds`` above grace + OTLP timeout + margin, so a
    deleted pod still pushes its failure.

    Returns:
        0 probe succeeded and was reported; 1 probe failed and the failure was reported;
        2 nothing reported (bad reference, undecorated function, missing installation, push
        rejected). Non-zero fails the Job, so ``kube_job_status_failed`` agrees with the
        dashboards.
    """
    # TODO: import module, getattr function, require _MARK -> _supervise -> _series -> print or _push
    #       log one JSON line per run
    raise NotImplementedError
