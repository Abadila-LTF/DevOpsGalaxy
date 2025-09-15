resource "kubernetes_namespace" "galaxy" {
  metadata {
    name = var.namespace_name
    labels = {
      "owner"      = "students"
      "stage"      = var.environment
      "managed-by" = "terraform"
      "project"    = "devops-galaxy"
    }
  }
}

# Output the namespace name for reference
output "namespace_name" {
  value       = kubernetes_namespace.galaxy.metadata[0].name
  description = "Name of the created Kubernetes namespace"
}
