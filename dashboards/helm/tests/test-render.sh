#!/usr/bin/env bash
set -euo pipefail

chart_dir="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

render_chart() { helm template dashboards-test "$@" 2> >(grep -v 'symbolic link' >&2); }
render() { render_chart "${chart_dir}" "$@"; }

assert_contains() {
    if ! grep -Fq -- "$2" <<<"$1"; then
        printf 'Expected render to contain:\n%s\n' "$2" >&2
        exit 1
    fi
}

assert_not_contains() {
    if grep -Fq -- "$2" <<<"$1"; then
        printf 'Expected render not to contain:\n%s\n' "$2" >&2
        exit 1
    fi
}

assert_fails() {
    local expected="$1" error
    shift
    if error="$(helm template dashboards-test "${chart_dir}" "$@" 2>&1 >/dev/null)"; then
        printf 'Expected render to fail with: %s\n' "${expected}" >&2
        exit 1
    fi
    if ! grep -Fq -- "${expected}" <<<"${error}"; then
        printf 'Expected error %q, got:\n%s\n' "${expected}" "${error}" >&2
        exit 1
    fi
}

values="$(mktemp)"
notes_chart="$(mktemp -d)"
trap 'rm -rf "${values}" "${notes_chart}"' EXIT
cat >"${values}" <<'EOF'
installations:
  canfar-skaha-prod: {system: canfar-system, workloads: canfar-workloads}
  src-skaha-staging: {system: canfar-src-staging, workloads: canfar-src-workloads-staging}
rules:
  enabled: true
  mimirAddress: http://mimir.example.svc
EOF

live="$(render -f "${values}")"
assert_contains "${live}" '"uid":"canfar-home"'
assert_contains "${live}" 'grafana_folder: "CANFAR Science Platform"'
assert_contains "${live}" '    namespace: canfar'
assert_contains "${live}" '- --namespaces=canfar'
assert_contains "${live}" 'argocd.argoproj.io/hook: PostSync'
assert_contains "${live}" 'helm.sh/hook: post-install,post-upgrade'
assert_contains "${live}" '- "--address=http://mimir.example.svc"'
assert_contains "${live}" 'automountServiceAccountToken: false'
assert_not_contains "${live}" 'delete-namespace'
assert_contains "${live}" "$(cat <<'EOF'
          - record: canfar_installation_info
            expr: vector(1)
            labels:
              installation: "src-skaha-staging"
              role: "workloads"
              namespace: "canfar-src-workloads-staging"
EOF
)"
if [[ $(grep -c -F 'record: canfar_installation_info' <<<"${live}") -ne 4 ]]; then
    printf 'Expected one canfar_installation_info rule per installation and role\n' >&2
    exit 1
fi
for group in canfar-sessions canfar-rollups canfar-daily canfar-daily-memory; do
    assert_contains "${live}" "name: ${group}"
done
assert_contains "${live}" 'and on (namespace, pod) canfar:session:info'
if [[ $(grep -c -F 'record: canfar:kind:cpu_used_cores:pod_max_1d' <<<"${live}") -ne 6 ]]; then
    printf 'Expected P10, P25, P50, P75, P90 and max of per-pod peak CPU used\n' >&2
    exit 1
fi

dev="$(render -f "${values}" --set dev=true)"
assert_contains "${dev}" 'grafana_folder: "CANFAR Science Platform Dev"'
assert_contains "${dev}" 'canfar-home-dev.json: |-'
assert_contains "${dev}" '"uid":"canfar-home-dev"'
assert_contains "${dev}" '/d/canfar-drilldown-dev'
assert_contains "${dev}" '"canfar-dev"'
assert_contains "${dev}" '    namespace: canfar-dev'
assert_contains "${dev}" '- --namespaces=canfar-dev'
assert_contains "${dev}" 'helm.sh/hook: pre-delete'
assert_contains "${dev}" '- delete-namespace'
if grep -Eo '"uid":"canfar-[a-z-]+"|/d/canfar-[a-z-]+' <<<"${dev}" | grep -Ev -- '-dev"?$'; then
    printf 'Expected every dev dashboard uid and link above to carry -dev\n' >&2
    exit 1
fi
if [[ $(grep -c '"uid":"canfar-[a-z-]*-dev"' <<<"${dev}") -ne $(grep -c '^  canfar-.*-dev.json: |-' <<<"${dev}") ]]; then
    printf 'Expected one -dev uid per dashboard ConfigMap\n' >&2
    exit 1
fi
custom="$(render -f "${values}" --set dev=true --set folder=Mine --set uidSuffix=-try --set rules.namespace=canfar-try)"
assert_contains "${custom}" 'grafana_folder: "Mine"'
assert_contains "${custom}" '"uid":"canfar-home-try"'
assert_contains "${custom}" '- --namespaces=canfar-try'

# kubectl apply and Argo CD copy each ConfigMap into an annotation, which holds 262144 bytes.
annotation_limit=262144
metadata_margin=32000
if awk -v max=$((annotation_limit - metadata_margin)) '/^data:/ {n = 0} {n += length($0) + gsub(/"/, "")} n > max {exit 1}' <<<"${live}"; then :; else
    printf 'Expected every dashboard ConfigMap to fit in an annotation\n' >&2
    exit 1
fi

placed="$(render -f "${values}" --set namespace=grafana-dashboards --set namespaceCreate=true)"
dashboards="$(grep -c 'grafana_folder:' <<<"${placed}")"
if [[ "${dashboards}" -eq 0 || $(grep -c '^  namespace: grafana-dashboards$' <<<"${placed}") -ne "${dashboards}" ]]; then
    printf 'Expected every dashboard ConfigMap in the configured namespace\n' >&2
    exit 1
fi
assert_contains "${placed}" 'kind: Namespace'
assert_not_contains "${live}" 'kind: Namespace'

assert_contains "${live}" '- "--id=anonymous"'
assert_not_contains "${live}" 'envFrom:'
assert_not_contains "${live}" 'kind: PrometheusRule'
login="$(render -f "${values}" --set rules.mimirTenant=canfar --set rules.mimirSecret=mimir-login)"
assert_contains "${login}" '- "--id=canfar"'
assert_contains "${login}" 'name: "mimir-login"'

operator="$(render -f "${values}" --set rules.mimirAddress= --set rules.labels.release=prometheus)"
assert_contains "${operator}" 'kind: PrometheusRule'
assert_contains "${operator}" '    release: prometheus'
assert_not_contains "${operator}" 'kind: Job'
assert_not_contains "${operator}" 'kind: ServiceAccount'
rule_count() { grep -cE '^ +(- )?record: ' <<<"$1"; }
if [[ $(rule_count "${operator}") -ne $(rule_count "${live}") ]]; then
    printf 'Expected the PrometheusRule to hold the same rules as the Mimir Job\n' >&2
    exit 1
fi

dots='[{"\](http|jvm|k8s|canfar\.metrics|host)\.[a-z]'
if grep -Eq "${dots}" <<<"${live}"; then
    printf 'Expected no dotted OpenTelemetry name by default\n' >&2
    exit 1
fi
assert_contains "${live}" 'canfar_metrics_readiness{k8s_namespace_name=~'
assert_contains "${live}" '\"$1\", \"host_name\"'
utf8="$(render -f "${values}" --set utf8MetricNames=true)"
assert_contains "${utf8}" '{\"canfar.metrics.readiness\",\"k8s.namespace.name\"=~'

# Only helm install prints NOTES.txt, and on Helm 3 its dry run needs a cluster.
cp -RL "${chart_dir}/." "${notes_chart}"
{ printf 'notes: |\n'; sed 's/^/  /' "${chart_dir}/templates/NOTES.txt"; } >"${notes_chart}/templates/notes.yaml"
notes() { render_chart "${notes_chart}" --show-only templates/notes.yaml "$@"; }
empty_notes="$(notes)"
assert_contains "${empty_notes}" 'NOT READY'
ready_notes="$(notes -f "${values}")"
assert_not_contains "${ready_notes}" 'NOT READY'
assert_contains "${ready_notes}" 'absent(canfar_metrics_readiness{k8s_namespace_name!=""})'

longest_release_name="$(helm template canfar-science-platform-observability-dashboards-dev1 "${chart_dir}" -f "${values}" --set dev=true 2> >(grep -v 'symbolic link' >&2))"
if [[ -n "$(grep -A4 '^kind:' <<<"${longest_release_name}" | grep -E '^(kind|  name):' | paste - - | sort | uniq -d)" ]]; then
    printf 'Expected unique object names for a long release name\n' >&2
    exit 1
fi

assert_fails "additional properties 'scrapeIntervalSeconds' not allowed" --set scrapeIntervalSeconds=15
assert_fails 'datasourceUid' --set datasourceUid=
assert_fails 'uidSuffix "dev" must be lowercase' --set uidSuffix=dev
assert_fails 'rules.namespace "Canfar Dev" must be' -f "${values}" --set-string 'rules.namespace=Canfar Dev'
assert_fails 'namespace "canfar-system" is claimed by both canfar-skaha-prod.system and src-skaha-staging.workloads' \
    -f "${values}" --set installations.src-skaha-staging.workloads=canfar-system
assert_fails 'namespace "canfar-system" is claimed by both canfar-skaha-prod.system and canfar-skaha-prod.workloads' \
    -f "${values}" --set installations.canfar-skaha-prod.workloads=canfar-system
assert_fails "missing property 'workloads'" --set installations.a.system=b
assert_fails "additional properties 'sytem' not allowed" --set installations.a.sytem=b
assert_fails 'rules.enabled needs installations' --set rules.enabled=true
assert_fails 'namespace "canfar-system" is claimed by both' \
    -f "${values}" --set rules.enabled=false --set installations.src-skaha-staging.system=canfar-system

printf 'canfar-dashboards render tests passed\n'
