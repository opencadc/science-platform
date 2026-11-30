#!/usr/bin/env bash
# Push the dashboards in this directory to the CANFAR Dev Grafana folder, beside the live set.
#
# Renders only the dashboard and Mimir-rule templates of this chart, with -dev uids and the
# canfar-dev rule namespace, and applies them with kubectl. The Grafana sidecar loads the
# ConfigMaps; the Job syncs the rules to the Mimir ruler. Nothing else in the chart is applied,
# and the release name differs from every Argo CD app, so Argo CD neither owns nor prunes them.
#
#   helm/dashboards/push-dev.sh            # apply
#   DRY_RUN=1 helm/dashboards/push-dev.sh  # print what would be applied
#
# Env: KUBE_CONTEXT (keel-prod), NAMESPACE (canfar-system-staging).
set -euo pipefail

chart="$(cd "$(dirname "$0")/.." && pwd)"
context="${KUBE_CONTEXT:-keel-prod}"
namespace="${NAMESPACE:-canfar-system-staging}"
release=canfar-dashboards-dev

# Stub values below only satisfy required checks in templates this script does not apply.
values="$(mktemp)"
trap 'rm -f "$values"' EXIT
cat >"$values" <<'EOF'
serviceAccount: {name: default}
grafanaDashboards:
  enabled: true
  folder: CANFAR Dev
  uidSuffix: -dev
  namespace: ""
  installations:
    canfar-skaha-prod: {system: canfar-system-production, workloads: canfar-workloads}
    canfar-skaha-staging: {system: canfar-system-staging, workloads: canfar-staging-workloads}
    src-skaha-prod: {system: canfar-src-production, workloads: canfar-src-workloads}
    src-skaha-staging: {system: canfar-src-staging, workloads: canfar-staging-src-workloads}
  rules:
    enabled: true
    namespace: canfar-dev
    mimirAddress: http://mimir-distributed-gateway.monitoring.svc
deployment: {skaha: {sessions: {userStorage: {nodeURIPrefix: "vos://example.org~arc"}}}}
metrics:
  clusterName: keel-prod
  rbac: {namespaces: [unused]}
  env: {METRICS_PROVIDERS__KUEUE__CLUSTER_QUEUES: '["cadc"]'}
EOF

render() {
  helm template "$release" "$chart" -n "$namespace" -f "$values" \
    --show-only templates/grafana-dashboards.yaml --show-only templates/mimir-rules.yaml
}

if [[ -n "${DRY_RUN:-}" ]]; then
  render
  exit 0
fi

manifest="$(render)"
k() { kubectl --context "$context" -n "$namespace" "$@"; }
# A Job's pod template is immutable, so replace the rules Job on every push.
k delete job "$release-mimir-rules" --ignore-not-found
k apply -f - <<<"$manifest"
k wait --for=condition=complete --timeout=180s "job/$release-mimir-rules" ||
  { k logs "job/$release-mimir-rules" --tail=50; exit 1; }
k logs "job/$release-mimir-rules" --tail=20
