# Terraform Configuration for DevOps Galaxy

This directory contains Terraform configuration files for managing the DevOps Galaxy infrastructure.

## Files Overview

- **`providers.tf`** - Terraform provider configuration (Kubernetes, Helm)
- **`namespace.tf`** - Kubernetes namespace resource definition
- **`monitoring.tf`** - Monitoring stack deployment with Helm
- **`variables.tf`** - Input variables and validation rules
- **`outputs.tf`** - Output values and access information
- **`dev.tfvars`** - Development environment variables
- **`prod.tfvars`** - Production environment variables

## Quick Start

1. **Initialize Terraform:**
   ```bash
   terraform init
   ```

2. **Plan deployment:**
   ```bash
   terraform plan
   ```

3. **Apply configuration:**
   ```bash
   terraform apply -auto-approve
   ```

4. **Access monitoring:**
   ```bash
   kubectl -n galaxy port-forward svc/monitoring-grafana 3000:80
   # Open http://localhost:3000 (admin/admin123)
   ```

## Environment-Specific Deployments

### Development Environment
```bash
terraform apply -var-file="dev.tfvars"
```

### Production Environment
```bash
terraform apply -var-file="prod.tfvars"
```

## Useful Commands

- **View current state:** `terraform state list`
- **Show resource details:** `terraform state show <resource_name>`
- **Destroy infrastructure:** `terraform destroy`
- **Format configuration:** `terraform fmt`
- **Validate configuration:** `terraform validate`

## Outputs

After deployment, Terraform provides:
- Namespace name and labels
- Monitoring release information
- Grafana and Prometheus access URLs
- Port-forward commands for easy access

## Best Practices

1. **Version Control:** Always commit Terraform files to Git
2. **State Management:** Use remote state backends for team collaboration
3. **Variable Validation:** Use validation rules for input variables
4. **Resource Naming:** Use consistent naming conventions
5. **Documentation:** Document complex configurations and dependencies
