{{- define "pangolin.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "pangolin.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "pangolin.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" -}}
{{- end -}}

{{- define "pangolin.labels" -}}
helm.sh/chart: {{ include "pangolin.chart" . }}
{{ include "pangolin.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "pangolin.selectorLabels" -}}
app.kubernetes.io/name: {{ include "pangolin.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "pangolin.secretName" -}}
{{- printf "%s-secret" (include "pangolin.fullname" .) -}}
{{- end -}}

{{- define "pangolin.serviceName" -}}
{{- printf "%s" (include "pangolin.fullname" .) -}}
{{- end -}}
