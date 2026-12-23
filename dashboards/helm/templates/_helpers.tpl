{{/* The chart name is fixed: under the Skaha chart's alias .Chart.Name is grafanaDashboards. */}}
{{- define "canfar-dashboards.fullname" -}}
{{- if contains "canfar-dashboards" .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-canfar-dashboards" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end }}

{{- define "canfar-dashboards.labels" -}}
helm.sh/chart: {{ printf "dashboards-%s" .Chart.Version | trunc 63 | trimSuffix "-" }}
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

{{- define "canfar-dashboards.mimirtoolPod" -}}
{{- $rules := .root.Values.rules -}}
restartPolicy: Never
serviceAccountName: {{ include "canfar-dashboards.serviceAccountName" .root }}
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
      {{- toYaml .args | nindent 6 }}
      - {{ printf "--address=%s" $rules.mimirAddress | quote }}
      - {{ printf "--id=%s" $rules.mimirTenant | quote }}
    {{- with $rules.mimirSecret }}
    envFrom:
      - secretRef:
          name: {{ . | quote }}
    {{- end }}
    resources:
      {{- toYaml $rules.resources | nindent 6 }}
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities:
        drop:
          - ALL
    {{- with .configMap }}
    volumeMounts:
      - name: rules
        mountPath: /rules
        readOnly: true
    {{- end }}
{{- with .configMap }}
volumes:
  - name: rules
    configMap:
      name: {{ . }}
{{- end }}
{{- end }}

{{/*
Prometheus replaces the dots in OTLP names with underscores by default. The JSON is written
with dots, so this rewrites it unless `utf8MetricNames`. host.name stays quoted: it is a
label_replace argument. The %-codes match queries inside Explore links.
*/}}
{{- define "canfar-dashboards.otlpNames" -}}
{{- $body := .json -}}
{{- if not .root.Values.utf8MetricNames -}}
{{- $label := "(?:http|jvm|k8s|server|result|cache|metrics|provider|lease|db)(?:\\.[a-z0-9_]+)+" -}}
{{- $quote := `(?:\\"|%5C%22)` -}}
{{- $body = regexReplaceAll (printf `(\{|%%7B)%s((?:canfar\.)?%s)%s(?:,|%%2C)(?:\s|%%20)*` $quote $label $quote) $body "${2}${1}" -}}
{{- $body = regexReplaceAll (printf `(?:\{|%%7B)%s((?:canfar\.)?%s)%s(?:\}|%%7D)` $quote $label $quote) $body "${1}" -}}
{{- $body = regexReplaceAll (printf `%s(%s)%s` $quote $label $quote) $body "${1}" -}}
{{- range regexFindAll (printf `\b(?:(?:canfar\.)?%s|host\.name)\b` $label) $body -1 | uniq -}}
{{- $body = replace . (. | replace "." "_") $body -}}
{{- end -}}
{{- end -}}
{{- $body -}}
{{- end }}

{{- define "canfar-dashboards.ruleGroups" -}}
{{- $inst := .Values.installations -}}
- name: canfar-installations
  interval: 1m
  rules:
  {{- range $id := keys $inst | sortAlpha }}
  {{- $e := index $inst $id }}
  {{- range $role := list "system" "workloads" }}
    - record: canfar_installation_info
      expr: vector(1)
      labels:
        installation: {{ $id | quote }}
        role: {{ $role | quote }}
        namespace: {{ index $e $role | quote }}
        {{- with $e.skaha }}
        skaha_url: {{ . | quote }}
        {{- end }}
  {{- end }}
  {{- end }}
{{ toYaml (.Files.Get "mimir/rules.yaml" | fromYaml).groups }}
{{- end }}
