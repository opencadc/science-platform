#!/usr/bin/env bash
set -euo pipefail

chart_dir="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

metrics_required_args=(
    --set metrics.clusterName=prod-cluster
    --set-string 'metrics.env.METRICS_PROVIDERS__KUEUE__NAMESPACES=["metrics-workloads"]'
    --set-string 'metrics.env.METRICS_PROVIDERS__KUEUE__CLUSTER_QUEUES=["cq-test"]'
)

helm dependency build "${chart_dir}" >/dev/null

if helm show values "${chart_dir}" | grep -Eq '^[[:space:]]*cacheBackend:'; then
    printf 'Expected root chart values to omit obsolete cacheBackend selector\n' >&2
    exit 1
fi

render_skaha_deployment() {
    helm template otel-test "${chart_dir}" \
        --show-only templates/skaha-tomcat-deployment.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        "$@"
}

render_metrics_rbac() {
    helm template metrics-rbac-test "${chart_dir}" \
        --show-only templates/metrics-rbac.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        --set metrics.rbac.enabled=true \
        "$@"
}

render_metrics_deployment() {
    helm template metrics-deployment-test "${chart_dir}" \
        --show-only templates/metrics-deployment.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        "$@"
}

render_metrics_networkpolicy() {
    helm template metrics-networkpolicy-test "${chart_dir}" \
        --show-only templates/metrics-networkpolicy.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        "$@"
}

render_mimir_rules() {
    helm template mimir-rules-test "${chart_dir}" \
        --show-only templates/mimir-rules.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        "$@"
}

# assert_fails <render function> <expected error> [helm args...]
assert_fails() {
    local render="$1"
    local expected="$2"
    shift 2
    local error
    local status

    set +e
    error="$("${render}" "$@" 2>&1 >/dev/null)"
    status=$?
    set -e

    if [[ ${status} -eq 0 ]] || ! grep -Fq -- "${expected}" <<<"${error}"; then
        printf 'Expected %s to fail with:\n%s\nGot (status %s):\n%s\n' "${render}" "${expected}" "${status}" "${error}" >&2
        exit 1
    fi
}

assert_not_contains() {
    local content="$1"
    local unexpected="$2"

    if grep -Fq -- "${unexpected}" <<<"${content}"; then
        printf 'Expected rendered chart not to contain:\n%s\n' "${unexpected}" >&2
        exit 1
    fi
}

assert_contains() {
    local content="$1"
    local expected="$2"

    if ! grep -Fq -- "${expected}" <<<"${content}"; then
        printf 'Expected rendered chart to contain:\n%s\n' "${expected}" >&2
        exit 1
    fi
}

assert_env_value() {
    local content="$1"
    local name="$2"
    local expected="$3"
    local block

    block="$(grep -A1 -F -- "- name: ${name}" <<<"${content}" || true)"
    if ! grep -Fq -- "value: \"${expected}\"" <<<"${block}"; then
        printf 'Expected rendered env %s to have value:\n%s\n' "${name}" "${expected}" >&2
        exit 1
    fi
}

assert_single_env_name() {
    local content="$1"
    local name="$2"
    local count

    count="$(grep -c -F -- "- name: ${name}" <<<"${content}" || true)"
    if [[ ${count} -ne 1 ]]; then
        printf 'Expected exactly one rendered env %s, got %s\n' "${name}" "${count}" >&2
        exit 1
    fi
}

assert_readiness_probe() {
    local content="$1"
    local path

    path="$(awk '/readinessProbe:/{capture=1} capture && /path:/{print $2; exit}' <<<"${content}")"
    if [[ ${path} != "/readyz" ]]; then
        printf 'Expected readiness probe path /readyz, got %s\n' "${path}" >&2
        exit 1
    fi
}

assert_liveness_probe() {
    local content="$1"
    local path

    path="$(awk '/livenessProbe:/{capture=1} capture && /path:/{print $2; exit}' <<<"${content}")"
    if [[ ${path} != "/healthz" ]]; then
        printf 'Expected liveness probe path /healthz, got %s\n' "${path}" >&2
        exit 1
    fi
}

assert_env_order() {
    local content="$1"
    local first_name="$2"
    local second_name="$3"
    local first_line
    local second_line

    first_line="$(grep -n -F -- "- name: ${first_name}" <<<"${content}" | cut -d: -f1 | head -n1)"
    second_line="$(grep -n -F -- "- name: ${second_name}" <<<"${content}" | cut -d: -f1 | head -n1)"
    if [[ -z ${first_line} || -z ${second_line} || ${first_line} -ge ${second_line} ]]; then
        printf 'Expected env %s before %s\n' "${first_name}" "${second_name}" >&2
        exit 1
    fi
}

assert_render_fails() {
    local expected="$1"
    shift
    local error
    local status

    set +e
    error="$(render_skaha_deployment "$@" 2>&1 >/dev/null)"
    status=$?
    set -e

    if [[ ${status} -eq 0 ]]; then
        printf 'Expected rendered chart to fail with:\n%s\n' "${expected}" >&2
        exit 1
    fi

    if ! grep -Fq "${expected}" <<<"${error}"; then
        printf 'Expected render error:\n%s\nGot:\n%s\n' "${expected}" "${error}" >&2
        exit 1
    fi
}

assert_metrics_render_fails() {
    local expected="$1"
    shift
    local error
    local status

    set +e
    error="$(render_metrics_deployment "$@" 2>&1 >/dev/null)"
    status=$?
    set -e

    if [[ ${status} -eq 0 ]]; then
        printf 'Expected Metrics render to fail with:\n%s\n' "${expected}" >&2
        exit 1
    fi

    if ! grep -Fq "${expected}" <<<"${error}"; then
        printf 'Expected Metrics render error:\n%s\nGot:\n%s\n' "${expected}" "${error}" >&2
        exit 1
    fi
}

disabled_render="$(render_skaha_deployment)"
assert_not_contains "${disabled_render}" "OTEL_"
assert_not_contains "${disabled_render}" "-javaagent:/opt/opentelemetry-javaagent/opentelemetry-javaagent.jar"

queue_render="$(
    render_skaha_deployment \
        --set deployment.skaha.sessions.kueue.default.queueName=cadc-default \
        --set deployment.skaha.sessions.kueue.default.priorityClass=high
)"
assert_env_value "${queue_render}" "SKAHA_QUEUE_DEFAULT_NAME" "cadc-default"
assert_env_value "${queue_render}" "SKAHA_QUEUE_DEFAULT_PRIORITY_CLASS" "high"
assert_not_contains "${queue_render}" "SKAHA_QUEUE_DEFAULT_COMMUNITY"

endpoint_only_render="$(render_skaha_deployment --set telemetry.otlp.destination=http://otel-collector:4318)"
assert_not_contains "${endpoint_only_render}" "OTEL_"
assert_not_contains "${endpoint_only_render}" "-javaagent:/opt/opentelemetry-javaagent/opentelemetry-javaagent.jar"

assert_render_fails \
    "telemetry.metrics is reserved for future skaha-metrics OpenTelemetry support" \
    --set telemetry.metrics=true \
    --set telemetry.otlp.destination=http://otel-collector:4318

enabled_render="$(
    render_skaha_deployment \
        --set telemetry.controller=true \
        --set telemetry.otlp.destination=http://otel-collector:4318 \
        --set telemetry.otlp.interval=15
)"
assert_env_value "${enabled_render}" "CATALINA_OPTS" "-javaagent:/opt/opentelemetry-javaagent/opentelemetry-javaagent.jar"
assert_env_value "${enabled_render}" "OTEL_SERVICE_NAME" "skaha-controller"
assert_env_value "${enabled_render}" "OTEL_METRICS_EXPORTER" "otlp"
assert_env_value "${enabled_render}" "OTEL_EXPORTER_OTLP_ENDPOINT" "http://otel-collector:4318"
assert_env_value "${enabled_render}" "OTEL_EXPORTER_OTLP_PROTOCOL" "http/protobuf"
assert_env_value "${enabled_render}" "OTEL_METRIC_EXPORT_INTERVAL" "15000"
assert_env_value "${enabled_render}" "OTEL_TRACES_EXPORTER" "none"
assert_env_value "${enabled_render}" "OTEL_LOGS_EXPORTER" "none"
assert_env_value "${enabled_render}" "OTEL_RESOURCE_ATTRIBUTES" "service.namespace=otel-test"

assert_render_fails \
    "deployment.skaha.extraEnv cannot set OTEL_RESOURCE_ATTRIBUTES" \
    --set 'deployment.skaha.extraEnv[0].name=OTEL_RESOURCE_ATTRIBUTES' \
    --set 'deployment.skaha.extraEnv[0].value=service.namespace=other'

assert_render_fails \
    "telemetry.controller is true but telemetry.otlp.destination is empty" \
    --set telemetry.controller=true

assert_render_fails \
    "telemetry.otlp.interval must be a positive integer number of seconds when telemetry.controller is true" \
    --set telemetry.controller=true \
    --set telemetry.otlp.destination=http://otel-collector:4318 \
    --set telemetry.otlp.interval=bogus

assert_render_fails \
    "deployment.skaha.extraEnv cannot set CATALINA_OPTS when telemetry.controller is true" \
    --set telemetry.controller=true \
    --set telemetry.otlp.destination=http://otel-collector:4318 \
    --set deployment.skaha.extraEnv[0].name=CATALINA_OPTS \
    --set deployment.skaha.extraEnv[0].value=-Xmx1g

assert_render_fails \
    "metrics is required and always enabled; remove metrics.enabled" \
    --set metrics.enabled=false

metrics_rbac_render="$(
    render_metrics_rbac
)"
assert_contains "${metrics_rbac_render}" 'resources: ["clusterqueues"]'
assert_contains "${metrics_rbac_render}" 'verbs: ["get"]'
assert_contains "${metrics_rbac_render}" 'resourceNames:'
assert_contains "${metrics_rbac_render}" '- "cq-test"'
assert_contains "${metrics_rbac_render}" 'resources: ["localqueues"]'
assert_contains "${metrics_rbac_render}" 'verbs: ["list"]'
assert_contains "${metrics_rbac_render}" '  - apiGroups: ["batch"]
    resources: ["jobs"]
    verbs: ["get", "list"]'
assert_contains "${metrics_rbac_render}" '  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]'
assert_contains "${metrics_rbac_render}" '  - apiGroups: ["metrics.k8s.io"]
    resources: ["pods"]
    verbs: ["get", "list"]'

metrics_clusterrole_render="$(
    awk '/^kind: ClusterRole$/{capture=1} capture{print} capture && /^---$/{exit}' \
        <<<"${metrics_rbac_render}"
)"
assert_contains "${metrics_clusterrole_render}" 'resources: ["clusterqueues"]'
assert_contains "${metrics_clusterrole_render}" 'resourceNames:'
assert_contains "${metrics_clusterrole_render}" '- "cq-test"'
assert_contains "${metrics_clusterrole_render}" 'verbs: ["get"]'
assert_not_contains "${metrics_clusterrole_render}" '"list"'
assert_not_contains "${metrics_clusterrole_render}" '"watch"'
assert_not_contains "${metrics_clusterrole_render}" '"jobs"'
assert_not_contains "${metrics_clusterrole_render}" '"pods"'

metrics_serviceaccount_render="$(
    render_metrics_deployment \
        --set serviceAccount.create=false \
        --set serviceAccount.name=shared-existing-sa
)"
assert_contains "${metrics_serviceaccount_render}" 'serviceAccountName: shared-existing-sa'
assert_not_contains "${metrics_serviceaccount_render}" 'serviceAccountName: default'

metrics_networkpolicy_render="$(
    render_metrics_networkpolicy \
        --set-string 'metrics.networkPolicy.egress.kubeApiServer[0].to[0].ipBlock.cidr=10.96.0.0/12' \
        --set metrics.networkPolicy.egress.kubeApiServer[0].ports[0].port=443 \
        --set metrics.networkPolicy.egress.kubeApiServer[0].ports[0].protocol=TCP \
        --set-string 'metrics.networkPolicy.egress.redis[0].to[0].ipBlock.cidr=10.0.0.0/8' \
        --set metrics.networkPolicy.egress.redis[0].ports[0].port=6379 \
        --set metrics.networkPolicy.egress.redis[0].ports[0].protocol=TCP \
        --set-string 'metrics.networkPolicy.egress.promql[0].to[0].ipBlock.cidr=192.0.2.0/24' \
        --set metrics.networkPolicy.egress.promql[0].ports[0].port=9090 \
        --set metrics.networkPolicy.egress.promql[0].ports[0].protocol=TCP \
        --set-string 'metrics.networkPolicy.egress.otlp[0].to[0].ipBlock.cidr=198.51.100.0/24' \
        --set metrics.networkPolicy.egress.otlp[0].ports[0].port=4318 \
        --set metrics.networkPolicy.egress.otlp[0].ports[0].protocol=TCP
)"
assert_contains "${metrics_networkpolicy_render}" 'kind: NetworkPolicy'
assert_contains "${metrics_networkpolicy_render}" 'run: metrics-networkpolicy-test-skaha-tomcat'
assert_contains "${metrics_networkpolicy_render}" 'app.kubernetes.io/name: skaha-metrics-api'
assert_contains "${metrics_networkpolicy_render}" 'port: 53'
assert_contains "${metrics_networkpolicy_render}" 'cidr: 10.96.0.0/12'
assert_contains "${metrics_networkpolicy_render}" 'port: 443'
assert_contains "${metrics_networkpolicy_render}" 'cidr: 10.0.0.0/8'
assert_contains "${metrics_networkpolicy_render}" 'port: 6379'
assert_contains "${metrics_networkpolicy_render}" 'cidr: 192.0.2.0/24'
assert_contains "${metrics_networkpolicy_render}" 'port: 9090'
assert_contains "${metrics_networkpolicy_render}" 'cidr: 198.51.100.0/24'
assert_contains "${metrics_networkpolicy_render}" 'port: 4318'
assert_contains "${metrics_networkpolicy_render}" 'app.kubernetes.io/instance: metrics-networkpolicy-test'
assert_contains "${metrics_networkpolicy_render}" 'podSelector: {}'
assert_not_contains "${metrics_networkpolicy_render}" 'kubernetes.io/metadata.name: kube-system'
assert_not_contains "${metrics_networkpolicy_render}" 'component: redis'
assert_not_contains "${metrics_networkpolicy_render}" 'component: collector'

external_redis_networkpolicy_render="$(
    render_metrics_networkpolicy \
        --set metrics.redis.url=redis://external-redis.example:6379/0
)"
assert_contains "${external_redis_networkpolicy_render}" 'podSelector: {}'

metrics_namespace_rbac_render="$(
    render_metrics_rbac \
        --set-string 'metrics.env.METRICS_PROVIDERS__KUEUE__NAMESPACES=["metrics-workloads"]'
)"
assert_contains "${metrics_namespace_rbac_render}" 'namespace: metrics-workloads'
assert_not_contains "${metrics_namespace_rbac_render}" 'namespace: canfar-workloads'

set +e
invalid_queue_error="$(
    render_metrics_rbac \
        --set-string 'metrics.env.METRICS_PROVIDERS__KUEUE__CLUSTER_QUEUES=["cq/a"]' \
        2>&1 >/dev/null
)"
invalid_queue_status=$?
set -e
if [[ ${invalid_queue_status} -eq 0 ]] || ! grep -Fq 'DNS-subdomain' <<<"${invalid_queue_error}"; then
    printf 'Expected invalid Metrics ClusterQueue name to fail DNS validation; got:\n%s\n' "${invalid_queue_error}" >&2
    exit 1
fi

assert_metrics_render_fails \
    "metrics.env.METRICS_CACHE__BACKEND is obsolete and must be exactly redis" \
    --set metrics.env.METRICS_CACHE__BACKEND=memory

assert_metrics_render_fails \
    "metrics.redis.url must start with redis:// or rediss://" \
    --set metrics.redis.url=http://redis.example:6379/0

assert_metrics_render_fails \
    "metrics.clusterName must be a real lower-case DNS cluster identity" \
    --set metrics.clusterName=UNKNOWN

assert_metrics_render_fails \
    "metricsBackend was renamed to metrics" \
    --set metricsBackend.clusterName=prod-cluster

bundled_redis_render="$(
    render_metrics_deployment \
        --namespace canfar \
        --set metrics.env.METRICS_REDIS_URL=redis://plaintext.example/0
)"
assert_env_value "${bundled_redis_render}" "METRICS_REDIS_URL" "redis://metrics-deployment-test-redis-master.canfar.svc.cluster.local:6379/0"
assert_not_contains "${bundled_redis_render}" 'plaintext.example'

metrics_contract_render="$(
    helm template metrics-contract-test "${chart_dir}" \
        --namespace canfar \
        --show-only templates/skaha-tomcat-deployment.yaml \
        --show-only templates/metrics-deployment.yaml \
        --show-only templates/serviceaccount.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        --set deployment.skaha.serviceAccountName=shared-skaha \
        --set metrics.serviceAccount.name=ignored-metrics-identity
)"
if [[ $(grep -c -F 'serviceAccountName: shared-skaha' <<<"${metrics_contract_render}") -ne 2 ]]; then
    printf 'Expected both Skaha and Metrics to use serviceAccountName shared-skaha\n' >&2
    exit 1
fi
if [[ $(grep -c -F 'kind: ServiceAccount' <<<"${metrics_contract_render}") -ne 1 ]]; then
    printf 'Expected exactly one chart-owned ServiceAccount for Skaha and Metrics\n' >&2
    exit 1
fi
assert_contains "${metrics_contract_render}" 'name: shared-skaha'
assert_not_contains "${metrics_contract_render}" 'ignored-metrics-identity'
assert_contains "${metrics_contract_render}" 'name: SKAHA_METRICS_BACKEND_URL'
assert_contains "${metrics_contract_render}" 'value: "http://metrics-contract-test-skaha-metrics-api-svc.canfar.svc.cluster.local:8000"'
assert_env_value "${metrics_contract_render}" "METRICS_PLATFORM_NAME" "canfar"
assert_env_value "${metrics_contract_render}" "SKAHA_METRICS_PLATFORM_NAME" "canfar"
assert_contains "${metrics_contract_render}" 'image: "images.opencadc.org/platform/metrics:v0.1.7"'

metrics_cache_secret_render="$(
    helm template metrics-cache-secret-test "${chart_dir}" \
        --show-only templates/metrics-cache-secret.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern
)"
assert_contains "${metrics_cache_secret_render}" "kind: Secret"
assert_contains "${metrics_cache_secret_render}" "name: metrics-cache-secret-test-skaha-metrics-cache"
assert_contains "${metrics_cache_secret_render}" "immutable: true"
assert_contains "${metrics_cache_secret_render}" "key-secret:"
assert_not_contains "${metrics_cache_secret_render}" "helm.sh/resource-policy: keep"
assert_not_contains "${metrics_cache_secret_render}" "argocd.argoproj.io/hook"
assert_not_contains "${metrics_cache_secret_render}" "METRICS_CACHE__KEY_SECRET"

metrics_probe_render="$(
    helm template metrics-probe-test "${chart_dir}" \
        --show-only templates/metrics-deployment.yaml \
        --show-only templates/skaha-tomcat-deployment.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern
)"
assert_readiness_probe "${metrics_probe_render}"
assert_liveness_probe "${metrics_probe_render}"

metrics_affinity_unset_render="$(render_metrics_deployment)"
assert_not_contains "${metrics_affinity_unset_render}" "nodeAffinity"

metrics_affinity_values="$(mktemp)"
cat >"${metrics_affinity_values}" <<'EOF'
metrics:
  nodeAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      nodeSelectorTerms:
        - matchExpressions:
            - key: nvidia.com/gpu
              operator: DoesNotExist
EOF
metrics_affinity_render="$(
    render_metrics_deployment \
        -f "${metrics_affinity_values}"
)"
rm -f "${metrics_affinity_values}"
# Exact PodSpec affinity stanza (including indent) so a mis-indented template fails.
assert_contains "${metrics_affinity_render}" "$(cat <<'EOF'
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
            - matchExpressions:
              - key: nvidia.com/gpu
                operator: DoesNotExist
      securityContext:
EOF
)"

metrics_env_render="$(
    helm template metrics-env-test "${chart_dir}" \
        --show-only templates/metrics-deployment.yaml \
        --show-only templates/skaha-tomcat-deployment.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        --set metrics.platformName=chart-platform \
        --set metrics.redis.url=rediss://production-redis.example:6380/1 \
        --set metrics.env.METRICS_PLATFORM_NAME=env-platform \
        --set metrics.env.METRICS_OTEL__POD_UID=unsafe-pod-uid \
        --set metrics.env.METRICS_CACHE__BACKEND=redis \
        --set metrics.env.METRICS_REDIS_URL=unsafe-redis-url \
        --set metrics.env.METRICS_CACHE__KEY_SECRET=unsafe-cache-secret \
        --set metrics.env.METRICS_PROVIDERS__PROMQL__ENABLED=false \
        --set metrics.env.METRICS_PROVIDERS__PROMQL__BASE_URL=http://unsafe-prometheus \
        --set metrics.env.METRICS_OTEL__METRICS_ENABLED=false \
        --set metrics.env.METRICS_OTEL__TRACES_ENABLED=true \
        --set metrics.env.METRICS_OTEL__LOGS_ENABLED=true \
        --set metrics.env.METRICS_OTEL__EXPORTER_OTLP_ENDPOINT=http://unsafe-otel \
        --set metrics.prometheus.url=http://prometheus.metrics.svc:9090 \
        --set metrics.otlp.endpoint=http://otel-collector.observability.svc:4318 \
        --set metrics.env.METRICS_CUSTOM_Z=last \
        --set metrics.env.METRICS_CUSTOM_A=first
)"
assert_single_env_name "${metrics_env_render}" "METRICS_PLATFORM_NAME"
assert_single_env_name "${metrics_env_render}" "METRICS_CLUSTER_NAME"
assert_single_env_name "${metrics_env_render}" "METRICS_OTEL__POD_UID"
assert_single_env_name "${metrics_env_render}" "METRICS_REDIS_URL"
assert_single_env_name "${metrics_env_render}" "METRICS_CACHE__KEY_SECRET"
assert_contains "${metrics_env_render}" 'fieldPath: metadata.uid'
assert_env_value "${metrics_env_render}" "METRICS_REDIS_URL" "rediss://production-redis.example:6380/1"
assert_contains "${metrics_env_render}" 'name: "metrics-env-test-skaha-metrics-cache"'
assert_contains "${metrics_env_render}" 'key: "key-secret"'
assert_contains "${metrics_env_render}" 'value: "env-platform"'
assert_env_value "${metrics_env_render}" "METRICS_CLUSTER_NAME" "prod-cluster"
assert_not_contains "${metrics_env_render}" 'METRICS_CACHE__BACKEND'
assert_contains "${metrics_env_render}" 'value: "first"'
assert_contains "${metrics_env_render}" 'value: "last"'
assert_not_contains "${metrics_env_render}" 'unsafe-pod-uid'
assert_not_contains "${metrics_env_render}" 'unsafe-redis-url'
assert_not_contains "${metrics_env_render}" 'unsafe-cache-secret'
assert_not_contains "${metrics_env_render}" 'METRICS_PROVIDERS__PROMQL__ENABLED'
assert_env_value "${metrics_env_render}" "METRICS_PROVIDERS__PROMQL__BASE_URL" "http://prometheus.metrics.svc:9090"
assert_env_value "${metrics_env_render}" "METRICS_OTEL__METRICS_ENABLED" "true"
assert_env_value "${metrics_env_render}" "METRICS_OTEL__EXPORTER_OTLP_ENDPOINT" "http://otel-collector.observability.svc:4318"
assert_not_contains "${metrics_env_render}" 'METRICS_OTEL__TRACES_ENABLED'
assert_not_contains "${metrics_env_render}" 'METRICS_OTEL__LOGS_ENABLED'
assert_not_contains "${metrics_env_render}" 'unsafe-prometheus'
assert_not_contains "${metrics_env_render}" 'unsafe-otel'
assert_env_order "${metrics_env_render}" "METRICS_CUSTOM_A" "METRICS_CUSTOM_Z"
assert_env_value "${metrics_env_render}" "SKAHA_METRICS_PLATFORM_NAME" "env-platform"

identity_render="$(render_metrics_deployment --namespace canfar-system)"
assert_env_value "${identity_render}" "METRICS_OTEL__SERVICE_NAME" "skaha-metrics"
assert_env_value "${identity_render}" "METRICS_OTEL__KUBERNETES_NAMESPACE" "canfar-system"
assert_env_value "${identity_render}" "OTEL_RESOURCE_ATTRIBUTES" "service.namespace=metrics-deployment-test"
for key in OTEL_RESOURCE_ATTRIBUTES METRICS_OTEL__SERVICE_NAME METRICS_OTEL__KUBERNETES_NAMESPACE; do
    assert_metrics_render_fails \
        "metrics.env.${key} is set by the chart (installation identity)" \
        --set "metrics.env.${key}=typed"
done

installations_values="$(mktemp)"
cat >"${installations_values}" <<'EOF'
grafanaDashboards:
  installations:
    canfar-skaha-prod: {system: canfar-system, workloads: canfar-workloads}
    src-skaha-staging: {system: canfar-src-staging, workloads: canfar-src-workloads-staging}
  rules:
    enabled: true
    mimirAddress: http://mimir.example.svc
EOF
mimir_rules_render="$(render_mimir_rules -f "${installations_values}")"
assert_contains "${mimir_rules_render}" "$(cat <<'EOF'
          - record: canfar_installation_info
            expr: vector(1)
            labels:
              installation: "src-skaha-staging"
              role: "workloads"
              namespace: "canfar-src-workloads-staging"
EOF
)"
assert_contains "${mimir_rules_render}" '    namespace: canfar'
assert_contains "${mimir_rules_render}" 'argocd.argoproj.io/hook: PostSync'
assert_contains "${mimir_rules_render}" 'helm.sh/hook: post-install,post-upgrade'
assert_contains "${mimir_rules_render}" '- --address=http://mimir.example.svc'
assert_contains "${mimir_rules_render}" '- --namespaces=canfar'
if [[ $(grep -c -F 'record: canfar_installation_info' <<<"${mimir_rules_render}") -ne 4 ]]; then
    printf 'Expected one canfar_installation_info rule per installation and role\n' >&2
    exit 1
fi
# The static groups from dashboards/rules.yaml follow, in the same file and rule namespace.
for group in canfar-sessions canfar-rollups canfar-daily; do
    assert_contains "${mimir_rules_render}" "name: ${group}"
done
assert_contains "${mimir_rules_render}" 'record: canfar:session:info'
assert_contains "${mimir_rules_render}" 'and on (namespace, pod) canfar:session:info'
if [[ $(grep -c -F 'record: canfar:kind:cpu_used_cores:pod_max_1d' <<<"${mimir_rules_render}") -ne 6 ]]; then
    printf 'Expected P10, P25, P50, P75, P90 and max of per-pod peak CPU used\n' >&2
    exit 1
fi

assert_fails render_mimir_rules \
    'namespace "canfar-system" is claimed by both canfar-skaha-prod.system and src-skaha-staging.workloads' \
    -f "${installations_values}" \
    --set grafanaDashboards.installations.src-skaha-staging.workloads=canfar-system
assert_fails render_mimir_rules \
    'namespace "canfar-system" is claimed by both canfar-skaha-prod.system and canfar-skaha-prod.workloads' \
    -f "${installations_values}" \
    --set grafanaDashboards.installations.canfar-skaha-prod.workloads=canfar-system
assert_fails render_mimir_rules \
    "grafanaDashboards.rules.mimirAddress is required" \
    -f "${installations_values}" \
    --set grafanaDashboards.rules.mimirAddress=
assert_fails render_mimir_rules \
    "grafanaDashboards.rules.enabled needs grafanaDashboards.installations" \
    --set grafanaDashboards.rules.enabled=true
# The map is checked even when the rules Job is off.
assert_fails render_metrics_deployment \
    'namespace "canfar-system" is claimed by both' \
    -f "${installations_values}" \
    --set grafanaDashboards.rules.enabled=false \
    --set grafanaDashboards.installations.src-skaha-staging.system=canfar-system
dev_rules_render="$(render_mimir_rules -f "${installations_values}" --set grafanaDashboards.rules.namespace=canfar-dev)"
assert_contains "${dev_rules_render}" '    namespace: canfar-dev'
assert_contains "${dev_rules_render}" '- --namespaces=canfar-dev'
assert_fails render_mimir_rules \
    'grafanaDashboards.rules.namespace "Canfar Dev" must be' \
    -f "${installations_values}" \
    --set-string 'grafanaDashboards.rules.namespace=Canfar Dev'
rm -f "${installations_values}"

# A second dashboard set (dev) gets its own uids, links and tag, so it never replaces the live set.
render_dashboards() {
    helm template dashboards-test "${chart_dir}" \
        --show-only templates/grafana-dashboards.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        --set grafanaDashboards.enabled=true \
        "$@"
}
live_dashboards="$(render_dashboards)"
dev_dashboards="$(render_dashboards --set grafanaDashboards.uidSuffix=-dev --set 'grafanaDashboards.folder=CANFAR Dev')"
assert_contains "${live_dashboards}" '"uid": "canfar-home"'
assert_contains "${dev_dashboards}" 'grafana_folder: "CANFAR Dev"'
assert_contains "${dev_dashboards}" 'canfar-home-dev.json: |-'
assert_contains "${dev_dashboards}" '"uid": "canfar-home-dev"'
assert_contains "${dev_dashboards}" '/d/canfar-drilldown-dev'
assert_contains "${dev_dashboards}" '"canfar-dev"'
if grep -Eo '"uid": "canfar-[a-z-]+"|/d/canfar-[a-z-]+' <<<"${dev_dashboards}" | grep -Ev -- '-dev"?$'; then
    printf 'Expected every dev dashboard uid and link above to carry -dev\n' >&2
    exit 1
fi
if [[ $(grep -c '^kind: ConfigMap' <<<"${dev_dashboards}") -ne $(grep -c '"uid": "canfar-[a-z-]*-dev"' <<<"${dev_dashboards}") ]]; then
    printf 'Expected one -dev uid per dashboard ConfigMap\n' >&2
    exit 1
fi
assert_fails render_dashboards \
    'grafanaDashboards.uidSuffix "dev" must be lowercase' \
    --set grafanaDashboards.uidSuffix=dev

long_release="release-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
long_name_render="$(
    helm template "${long_release}" "${chart_dir}" \
        --show-only templates/metrics-deployment.yaml \
        --show-only templates/metrics-service.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern
)"
deployment_name="$(awk '/^kind: Deployment/{capture=1; next} capture && /^  name:/{print $2; exit}' <<<"${long_name_render}")"
service_name="$(awk '/^kind: Service/{capture=1; next} capture && /^  name:/{print $2; exit}' <<<"${long_name_render}")"
if [[ -z ${deployment_name} || -z ${service_name} || ${deployment_name} == "${service_name}" ]]; then
    printf 'Expected distinct long-release Metrics Deployment and Service names, got %s and %s\n' "${deployment_name}" "${service_name}" >&2
    exit 1
fi
if [[ ${#deployment_name} -gt 63 || ${#service_name} -gt 63 ]]; then
    printf 'Expected long-release Metrics names to fit DNS limits, got %s and %s\n' "${deployment_name}" "${service_name}" >&2
    exit 1
fi
if [[ ${deployment_name} != *-skaha-metrics-api || ${service_name} != *-skaha-metrics-api-svc ]]; then
    printf 'Expected long-release Metrics names to preserve suffixes, got %s and %s\n' "${deployment_name}" "${service_name}" >&2
    exit 1
fi

long_release_variant="${long_release}y"
long_variant_render="$(
    helm template "${long_release_variant}" "${chart_dir}" \
        --show-only templates/metrics-deployment.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern
)"
variant_deployment_name="$(awk '/^kind: Deployment/{capture=1; next} capture && /^  name:/{print $2; exit}' <<<"${long_variant_render}")"
if [[ -z ${variant_deployment_name} || ${deployment_name} == "${variant_deployment_name}" ]]; then
    printf 'Expected distinct long-release Metrics Deployment names, got %s and %s\n' "${deployment_name}" "${variant_deployment_name}" >&2
    exit 1
fi

metrics_ingress_default="$(
    helm template metrics-ingress-default "${chart_dir}" \
        --show-only templates/skaha-ingress.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern
)"
assert_not_contains "${metrics_ingress_default}" "skaha-metrics-api-svc"

metrics_ingress_enabled="$(
    helm template metrics-ingress-enabled "${chart_dir}" \
        --show-only templates/skaha-ingress.yaml \
        "${metrics_required_args[@]}" \
        --set deployment.skaha.sessions.userStorage.nodeURIPrefix=vos://storage.example.org~cavern \
        --set metrics.ingress.enabled=true
)"
assert_contains "${metrics_ingress_enabled}" "skaha-metrics-api-svc"
assert_contains "${metrics_ingress_enabled}" "path: /apis/canfar.net/v1alpha1/metrics"
