# Advanced Terraform Examples for DevOps Galaxy
# These examples demonstrate more complex Terraform patterns

# Example 1: Conditional Resources
resource "kubernetes_config_map" "galaxy_config" {
  count = var.enable_monitoring ? 1 : 0
  
  metadata {
    name      = "galaxy-config"
    namespace = kubernetes_namespace.galaxy.metadata[0].name
  }
  
  data = {
    environment = var.environment
    app_name    = "devops-galaxy"
    version     = "1.0.0"
  }
}

# Example 2: Data Sources
data "kubernetes_service" "monitoring_grafana" {
  count = var.enable_monitoring ? 1 : 0
  
  metadata {
    name      = "monitoring-grafana"
    namespace = kubernetes_namespace.galaxy.metadata[0].name
  }
  
  depends_on = [helm_release.monitoring]
}

# Example 3: Local Values
locals {
  common_labels = {
    "app.kubernetes.io/name"     = "devops-galaxy"
    "app.kubernetes.io/version"  = "1.0.0"
    "app.kubernetes.io/managed-by" = "terraform"
    "environment"                = var.environment
  }
  
  namespace_name = "${var.namespace_name}-${var.environment}"
}

# Example 4: Resource with Local Values
resource "kubernetes_deployment" "galaxy_app" {
  count = var.enable_monitoring ? 1 : 0
  
  metadata {
    name      = "galaxy-app"
    namespace = kubernetes_namespace.galaxy.metadata[0].name
    labels    = local.common_labels
  }
  
  spec {
    replicas = 2
    
    selector {
      match_labels = local.common_labels
    }
    
    template {
      metadata {
        labels = local.common_labels
      }
      
      spec {
        container {
          name  = "galaxy-app"
          image = "registry.gitlab.com/group/project/devops-galaxy:latest"
          
          port {
            container_port = 8000
          }
          
          env {
            name  = "ENVIRONMENT"
            value = var.environment
          }
          
          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
          }
        }
      }
    }
  }
}

# Example 5: Service for the Application
resource "kubernetes_service" "galaxy_app" {
  count = var.enable_monitoring ? 1 : 0
  
  metadata {
    name      = "galaxy-app"
    namespace = kubernetes_namespace.galaxy.metadata[0].name
    labels    = local.common_labels
  }
  
  spec {
    selector = local.common_labels
    
    port {
      port        = 80
      target_port = 8000
    }
    
    type = "ClusterIP"
  }
}

# Example 6: Ingress for External Access
resource "kubernetes_ingress_v1" "galaxy_app" {
  count = var.enable_monitoring ? 1 : 0
  
  metadata {
    name      = "galaxy-app"
    namespace = kubernetes_namespace.galaxy.metadata[0].name
    labels    = local.common_labels
    
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    }
  }
  
  spec {
    rule {
      host = "galaxy.${var.environment}.local"
      
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          
          backend {
            service {
              name = kubernetes_service.galaxy_app[0].metadata[0].name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}

# Example 7: ServiceMonitor for Application Metrics
resource "kubernetes_manifest" "galaxy_servicemonitor" {
  count = var.enable_monitoring ? 1 : 0
  
  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"
    metadata = {
      name      = "galaxy-app"
      namespace = kubernetes_namespace.galaxy.metadata[0].name
      labels    = local.common_labels
    }
    spec = {
      selector = {
        matchLabels = local.common_labels
      }
      endpoints = [
        {
          port     = "http"
          path     = "/metrics"
          interval = "15s"
        }
      ]
    }
  }
}
