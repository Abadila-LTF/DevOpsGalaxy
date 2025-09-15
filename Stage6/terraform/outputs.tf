output "namespace_name" {
  value       = kubernetes_namespace.galaxy.metadata[0].name
  description = "Name of the created Kubernetes namespace"
}

output "namespace_labels" {
  value       = kubernetes_namespace.galaxy.metadata[0].labels
  description = "Labels applied to the namespace"
}

output "monitoring_release_name" {
  value       = helm_release.monitoring.name
  description = "Name of the Helm release for monitoring"
}

output "monitoring_namespace" {
  value       = helm_release.monitoring.namespace
  description = "Namespace where monitoring is installed"
}

output "grafana_access" {
  value = {
    url         = "http://localhost:3000"
    username    = "admin"
    password    = var.grafana_admin_password
    port_forward = "kubectl -n ${kubernetes_namespace.galaxy.metadata[0].name} port-forward svc/monitoring-grafana 3000:80"
  }
  description = "Grafana access information"
}

output "prometheus_access" {
  value = {
    url         = "http://localhost:9090"
    port_forward = "kubectl -n ${kubernetes_namespace.galaxy.metadata[0].name} port-forward svc/monitoring-prometheus-server 9090:80"
  }
  description = "Prometheus access information"
}

output "environment_info" {
  value = {
    environment = var.environment
    namespace   = var.namespace_name
    managed_by  = "terraform"
  }
  description = "Environment deployment information"
}
