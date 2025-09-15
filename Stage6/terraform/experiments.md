# Terraform Experiments and Advanced Examples

This document provides additional experiments and examples to deepen your understanding of Terraform and Infrastructure as Code.

## Experiment 1: State Management

### View Current State
```bash
# List all resources in state
terraform state list

# Show details of a specific resource
terraform state show kubernetes_namespace.galaxy

# Show state in JSON format
terraform state show -json kubernetes_namespace.galaxy
```

### Import Existing Resources
```bash
# Import an existing namespace
terraform import kubernetes_namespace.galaxy galaxy

# Import an existing Helm release
terraform import helm_release.monitoring galaxy/monitoring
```

### Remove Resources from State
```bash
# Remove a resource from state (without destroying it)
terraform state rm kubernetes_namespace.galaxy
```

## Experiment 2: Workspaces

### Create and Use Workspaces
```bash
# List workspaces
terraform workspace list

# Create a new workspace
terraform workspace new staging

# Switch to a workspace
terraform workspace select staging

# Deploy to staging
terraform apply -var-file="staging.tfvars"

# Switch back to default
terraform workspace select default
```

## Experiment 3: Modules

### Create a Module Structure
```
modules/
├── monitoring/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
└── application/
    ├── main.tf
    ├── variables.tf
    └── outputs.tf
```

### Use Modules in Main Configuration
```hcl
module "monitoring" {
  source = "./modules/monitoring"
  
  namespace_name = var.namespace_name
  environment    = var.environment
}

module "application" {
  source = "./modules/application"
  
  namespace_name = var.namespace_name
  environment    = var.environment
  
  depends_on = [module.monitoring]
}
```

## Experiment 4: Dynamic Blocks

### Dynamic Resource Configuration
```hcl
resource "kubernetes_deployment" "galaxy_app" {
  metadata {
    name      = "galaxy-app"
    namespace = kubernetes_namespace.galaxy.metadata[0].name
  }
  
  spec {
    replicas = var.replica_count
    
    selector {
      match_labels = {
        app = "galaxy-app"
      }
    }
    
    template {
      metadata {
        labels = {
          app = "galaxy-app"
        }
      }
      
      spec {
        dynamic "container" {
          for_each = var.containers
          content {
            name  = container.value.name
            image = container.value.image
            
            dynamic "port" {
              for_each = container.value.ports
              content {
                container_port = port.value
              }
            }
            
            dynamic "env" {
              for_each = container.value.env_vars
              content {
                name  = env.key
                value = env.value
              }
            }
          }
        }
      }
    }
  }
}
```

## Experiment 5: Remote State

### Configure Remote State Backend
```hcl
terraform {
  backend "s3" {
    bucket = "devops-galaxy-terraform-state"
    key    = "galaxy/terraform.tfstate"
    region = "us-west-2"
  }
}
```

### Use Consul Backend
```hcl
terraform {
  backend "consul" {
    address = "consul.example.com:8500"
    path    = "galaxy/terraform"
  }
}
```

## Experiment 6: Provisioners

### Use Local-Exec Provisioner
```hcl
resource "kubernetes_deployment" "galaxy_app" {
  # ... deployment configuration ...
  
  provisioner "local-exec" {
    command = "kubectl rollout status deployment/galaxy-app -n ${self.metadata[0].namespace}"
  }
}
```

### Use Remote-Exec Provisioner
```hcl
resource "kubernetes_deployment" "galaxy_app" {
  # ... deployment configuration ...
  
  provisioner "remote-exec" {
    inline = [
      "kubectl get pods -n ${self.metadata[0].namespace}",
      "kubectl logs -l app=galaxy-app -n ${self.metadata[0].namespace}"
    ]
  }
}
```

## Experiment 7: Data Sources

### Query Existing Resources
```hcl
# Get current Kubernetes context
data "kubernetes_config_map" "current_context" {
  metadata {
    name      = "kube-root-ca.crt"
    namespace = "kube-system"
  }
}

# Get existing namespace
data "kubernetes_namespace" "existing" {
  metadata {
    name = "default"
  }
}

# Use data source in resource
resource "kubernetes_deployment" "galaxy_app" {
  metadata {
    name      = "galaxy-app"
    namespace = data.kubernetes_namespace.existing.metadata[0].name
  }
  
  # ... rest of configuration ...
}
```

## Experiment 8: Custom Validation

### Advanced Variable Validation
```hcl
variable "replica_count" {
  description = "Number of replicas for the deployment"
  type        = number
  default     = 2
  
  validation {
    condition     = var.replica_count > 0 && var.replica_count <= 10
    error_message = "Replica count must be between 1 and 10."
  }
}

variable "environment" {
  description = "Environment name"
  type        = string
  
  validation {
    condition     = can(regex("^(dev|staging|prod)$", var.environment))
    error_message = "Environment must be one of: dev, staging, prod."
  }
}
```

## Experiment 9: Conditional Resources

### Deploy Resources Based on Conditions
```hcl
# Only create monitoring in non-dev environments
resource "helm_release" "monitoring" {
  count = var.environment != "dev" ? 1 : 0
  
  name       = "monitoring"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.galaxy.metadata[0].name
  
  # ... rest of configuration ...
}

# Create different resources based on environment
resource "kubernetes_deployment" "galaxy_app" {
  count = var.environment == "prod" ? 3 : 1
  
  metadata {
    name      = "galaxy-app-${count.index + 1}"
    namespace = kubernetes_namespace.galaxy.metadata[0].name
  }
  
  # ... rest of configuration ...
}
```

## Experiment 10: Output Dependencies

### Complex Outputs with Dependencies
```hcl
output "deployment_info" {
  value = {
    namespace = kubernetes_namespace.galaxy.metadata[0].name
    replicas  = var.environment == "prod" ? 3 : 1
    image     = "registry.gitlab.com/group/project/devops-galaxy:${var.environment}"
    monitoring_enabled = var.enable_monitoring
  }
  
  description = "Complete deployment information"
}

output "access_urls" {
  value = var.enable_monitoring ? {
    grafana    = "http://localhost:3000"
    prometheus = "http://localhost:9090"
    application = "http://localhost:8080"
  } : {
    application = "http://localhost:8080"
  }
  
  description = "Access URLs for deployed services"
}
```

## Best Practices Demonstrated

1. **State Management**: Use workspaces for environment separation
2. **Modularity**: Break down complex configurations into modules
3. **Validation**: Use input validation to prevent configuration errors
4. **Conditional Logic**: Deploy resources based on environment or conditions
5. **Data Sources**: Query existing resources to avoid duplication
6. **Dynamic Blocks**: Create flexible resource configurations
7. **Remote State**: Store state in shared backends for team collaboration
8. **Provisioners**: Execute commands after resource creation
9. **Complex Outputs**: Provide comprehensive deployment information
10. **Documentation**: Document all experiments and examples

## Next Steps

1. Try each experiment in a separate Terraform configuration
2. Combine multiple patterns in a single configuration
3. Create your own modules for reusable infrastructure
4. Implement remote state backends for team collaboration
5. Explore Terraform Cloud for advanced features
