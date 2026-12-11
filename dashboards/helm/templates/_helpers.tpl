{{/* The chart name is fixed: under the Skaha chart's alias .Chart.Name is grafanaDashboards. */}}
{{- define "canfar-dashboards.fullname" -}}
{{- if contains "canfar-dashboards" .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-canfar-dashboards" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end }}

{{- define "canfar-dashboards.labels" -}}
helm.sh/chart: {{ printf "canfar-dashboards-%s" .Chart.Version | trunc 63 | trimSuffix "-" }}
app.kubernetes.io/name: canfar-dashboards
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "canfar-dashboards.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
{{- .Values.serviceAccount.name | default (include "canfar-dashboards.fullname" .) -}}
{{- else -}}
{{- .Values.serviceAccount.name | default "default" -}}
{{- end -}}
{{- end }}

{{/* Settings that `dev` defaults. */}}
{{- define "canfar-dashboards.folder" -}}
{{- .Values.folder | default (ternary "CANFAR Science Platform Dev" "CANFAR Science Platform" (.Values.dev | default false)) -}}
{{- end }}

{{- define "canfar-dashboards.uidSuffix" -}}
{{- $suffix := .Values.uidSuffix | default (ternary "-dev" "" (.Values.dev | default false)) -}}
{{- if and $suffix (not (regexMatch "^(-[a-z0-9]+)+$" $suffix)) -}}
{{- fail (printf "uidSuffix %q must be lowercase and start with '-', e.g. -dev" $suffix) -}}
{{- end -}}
{{- $suffix -}}
{{- end }}

{{- define "canfar-dashboards.ruleNamespace" -}}
{{- $ns := .Values.rules.namespace | default (ternary "canfar-dev" "canfar" (.Values.dev | default false)) -}}
{{- if not (regexMatch "^[a-z0-9]([-a-z0-9]*[a-z0-9])?$" $ns) -}}
{{- fail (printf "rules.namespace %q must be lowercase letters, digits and '-'" $ns) -}}
{{- end -}}
{{- $ns -}}
{{- end }}

{{/* Pod spec shared by the rules Jobs; the caller passes (list $ctx $args). */}}
{{- define "canfar-dashboards.mimirtoolPod" -}}
{{- $ctx := index . 0 -}}
{{- $rules := $ctx.Values.rules -}}
restartPolicy: Never
serviceAccountName: {{ include "canfar-dashboards.serviceAccountName" $ctx }}
automountServiceAccountToken: false
securityContext:
  runAsNonRoot: true
  runAsUser: 65534
  runAsGroup: 65534
  seccompProfile:
    type: RuntimeDefault
containers:
  - name: mimirtool
    image: {{ required "rules.image is required" $rules.image | quote }}
    args:
      {{- toYaml (index . 1) | nindent 6 }}
    resources:
      {{- toYaml $rules.resources | nindent 6 }}
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities:
        drop:
          - ALL
{{- end }}
