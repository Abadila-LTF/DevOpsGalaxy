resource "helm_release" "monitoring" {
  name       = "monitoring"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.galaxy.metadata[0].name
  version    = var.monitoring_chart_version

  values = [<<EOF
grafana:
  adminPassword: "admin123"
  defaultDashboardsTimezone: browser
  service:
    type: NodePort
    nodePort: 30000
  persistence:
    enabled: true
    size: 1Gi

prometheus:
  service:
    type: NodePort
    nodePort: 30001
  prometheusSpec:
    retention: 30d
    storageSpec:
      volumeClaimTemplate:
        spec:
          storageClassName: standard
          accessModes: ["ReadWriteOnce"]
          resources:
            requests:
              storage: 10Gi

alertmanager:
  service:
    type: NodePort
    nodePort: 30002
EOF
  ]

  depends_on = [kubernetes_namespace.galaxy]
}

# Output Grafana access information
output "grafana_url" {
  value       = "http://localhost:3000"
  description = "Grafana access URL (use port-forward)"
}

output "grafana_credentials" {
  value       = "admin / admin123"
  description = "Grafana login credentials"
}

output "prometheus_url" {
  value       = "http://localhost:9090"
  description = "Prometheus access URL (use port-forward)"
}
