# 🏗️ Stage 6 – Terraform

---

## 🎯 Learning Objectives

- Understand **why Infrastructure as Code matters**.
- Learn **Terraform basics**: providers, resources, state.
- Use Terraform to **manage Kubernetes infra** (namespace, labels).
- Automate installing monitoring (Prometheus/Grafana) with Helm provider.
- Compare manual vs automated infra management.

---

## 📑 Course Content

**1 — Transition from Observability**

**"We installed monitoring by hand… what if we need to rebuild everything tomorrow?"**

*[Visual: Prometheus & Grafana installed manually → question mark over rebuilding infrastructure]*

We've successfully set up observability with Prometheus and Grafana, but we did it manually with `kubectl` and `helm` commands. What happens when we need to:
- Rebuild the entire environment?
- Deploy to multiple environments (dev, staging, prod)?
- Ensure consistency across teams?
- Track infrastructure changes over time?

This is where Infrastructure as Code (IaC) becomes essential.

---

**2 — What is Infrastructure as Code (IaC)?**

**IaC = Manage Infrastructure Like Code**

**Key Principles:**
- **Versioned**: Infrastructure changes tracked in Git
- **Reproducible**: Same configuration produces same infrastructure
- **Collaborative**: Teams can review and approve infrastructure changes
- **Auditable**: Complete history of infrastructure modifications

**Popular IaC Tools:**
- **Terraform** → Multi-cloud infrastructure provisioning
- **Ansible** → Configuration management and automation
- **Pulumi** → Infrastructure as code using familiar programming languages
- **CloudFormation** → AWS-native infrastructure as code

**Benefits:**
- **Reproducibility**: Rebuild environments consistently
- **Team Collaboration**: Infrastructure changes go through code review
- **Auditability**: Track who changed what and when
- **Disaster Recovery**: Quickly rebuild entire environments

---

**3 — Terraform Basics**

**Terraform = Infrastructure Provisioning Tool**

**Written in HCL (HashiCorp Configuration Language):**
- Human-readable configuration syntax
- Declarative approach (describe desired state)
- Version-controlled and collaborative

**Core Concepts:**

**Providers** = API clients for different platforms:
- `kubernetes` → Manage Kubernetes resources
- `helm` → Install Helm charts
- `aws` → Manage AWS resources
- `google` → Manage Google Cloud resources

**Resources** = Infrastructure components you create:
- `kubernetes_namespace` → Kubernetes namespace
- `helm_release` → Helm chart installation
- `aws_instance` → EC2 instance
- `google_compute_instance` → GCP VM

**State** = Record of what Terraform has created:
- Tracks current infrastructure state
- Enables planning and updating
- Stored in state files or remote backends

---

**4 — Our Plan for Today**

**What We'll Accomplish:**

1. **Create Kubernetes Namespace** → Use Terraform to manage namespaces
2. **Install Monitoring Stack** → Automate Prometheus/Grafana with Helm provider
3. **Compare Approaches** → Manual vs automated infrastructure management
4. **Explore State Management** → Understand Terraform state and planning

This hands-on approach will demonstrate the power of Infrastructure as Code.

---

---

## 🧑‍💻 Practice (Lab)

### **Step 1 — Install Terraform**

**macOS:**
```bash
brew install terraform
```

**Windows:**
```bash
choco install terraform
```

**Linux:**
```bash
# Download and install from HashiCorp
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/
```

**Verify installation:**
```bash
terraform version
```

### **Step 2 — Create Terraform Configuration**

Create the `terraform/` directory and configuration files:

### **`terraform/providers.tf`**

```hcl
terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.32"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}
```

### **`terraform/namespace.tf`**

```hcl
resource "kubernetes_namespace" "galaxy" {
  metadata {
    name = "galaxy"
    labels = {
      "owner" = "students"
      "stage" = "dev"
      "managed-by" = "terraform"
    }
  }
}

# Output the namespace name for reference
output "namespace_name" {
  value = kubernetes_namespace.galaxy.metadata[0].name
}
```

### **`terraform/monitoring.tf`**

```hcl
resource "helm_release" "monitoring" {
  name       = "monitoring"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.galaxy.metadata[0].name
  version    = "62.7.0"

  values = [<<EOF
grafana:
  adminPassword: "admin123"
  defaultDashboardsTimezone: browser
  service:
    type: NodePort
    nodePort: 30000

prometheus:
  service:
    type: NodePort
    nodePort: 30001
EOF
  ]

  depends_on = [kubernetes_namespace.galaxy]
}

# Output Grafana access information
output "grafana_url" {
  value = "http://localhost:3000"
  description = "Grafana access URL (use port-forward)"
}

output "grafana_credentials" {
  value = "admin / admin123"
  description = "Grafana login credentials"
}
```

### **`terraform/variables.tf`**

```hcl
variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "namespace_name" {
  description = "Kubernetes namespace name"
  type        = string
  default     = "galaxy"
}

variable "monitoring_chart_version" {
  description = "Version of the kube-prometheus-stack chart"
  type        = string
  default     = "62.7.0"
}
```

### **Step 3 — Initialize and Apply**

**Initialize Terraform:**
```bash
cd terraform
terraform init
```

**Plan the deployment:**
```bash
terraform plan
```

**Apply the configuration:**
```bash
terraform apply -auto-approve
```

### **Step 4 — Verify Infrastructure**

**Check created resources:**
```bash
# Verify namespace
kubectl get ns galaxy

# Check monitoring pods
kubectl get pods -n galaxy

# Check services
kubectl get svc -n galaxy
```

**Access Grafana:**
```bash
# Port forward to Grafana
kubectl -n galaxy port-forward svc/monitoring-grafana 3000:80

# Access at http://localhost:3000 (admin/admin123)
```

---

## 🔬 Extra Experiments

### **Experiment 1: Destroy and Recreate**

**Destroy infrastructure:**
```bash
terraform destroy -auto-approve
```

**Verify everything is gone:**
```bash
kubectl get ns galaxy  # Should not exist
```

**Recreate with single command:**
```bash
terraform apply -auto-approve
```

### **Experiment 2: Modify Configuration**

**Update namespace labels:**
```hcl
# In terraform/namespace.tf, add more labels
resource "kubernetes_namespace" "galaxy" {
  metadata {
    name = "galaxy"
    labels = {
      "owner" = "students"
      "stage" = "dev"
      "managed-by" = "terraform"
      "version" = "1.0"
      "team" = "devops"
    }
  }
}
```

**Apply changes:**
```bash
terraform plan  # See what will change
terraform apply -auto-approve
```

**Verify changes:**
```bash
kubectl get ns galaxy --show-labels
```

### **Experiment 3: State Management**

**View current state:**
```bash
terraform state list
terraform state show kubernetes_namespace.galaxy
```

**Import existing resource (if needed):**
```bash
terraform import kubernetes_namespace.galaxy galaxy
```

### **Experiment 4: Multiple Environments**

**Create environment-specific configurations:**

**`terraform/dev.tfvars`:**
```hcl
environment = "dev"
namespace_name = "galaxy-dev"
monitoring_chart_version = "62.7.0"
```

**`terraform/prod.tfvars`:**
```hcl
environment = "prod"
namespace_name = "galaxy-prod"
monitoring_chart_version = "62.7.0"
```

**Deploy to different environments:**
```bash
# Deploy to dev
terraform apply -var-file="dev.tfvars"

# Deploy to prod
terraform apply -var-file="prod.tfvars"
```

---

## 🤔 Reflection Questions

**Key Questions to Consider:**
- How is Terraform different from `kubectl apply`?
- What are the risks of not using IaC in production?
- How does Terraform integrate with CI/CD pipelines?
- What are the benefits of version-controlled infrastructure?
- How does Terraform state help with infrastructure management?

👉 **Next Stage**: *We've completed the full DevOps journey from code to infrastructure!*

---

## ✅ Stage 6 Deliverables

**Students now have:**
- Understanding of Infrastructure as Code concepts
- Experience with Terraform configuration and deployment
- Automated infrastructure management with Terraform
- Knowledge of Terraform state and planning
- Ability to reproduce infrastructure consistently

**Complete DevOps Journey Achieved:**
- **Code** → Application development
- **Container** → Docker containerization
- **Compose** → Multi-container orchestration
- **K8s** → Production container orchestration
- **CI/CD** → Automated deployment pipeline
- **Observability** → Monitoring and alerting
- **IaC** → Infrastructure as Code

---

## 📁 Files in this Stage

- [`terraform/providers.tf`](./terraform/providers.tf) - Terraform provider configuration
- [`terraform/namespace.tf`](./terraform/namespace.tf) - Kubernetes namespace resource
- [`terraform/monitoring.tf`](./terraform/monitoring.tf) - Monitoring stack with Helm
- [`terraform/variables.tf`](./terraform/variables.tf) - Terraform variables
- [`terraform/outputs.tf`](./terraform/outputs.tf) - Terraform outputs
- [`terraform/dev.tfvars`](./terraform/dev.tfvars) - Development environment variables
- [`terraform/prod.tfvars`](./terraform/prod.tfvars) - Production environment variables
- [`setup-terraform.sh`](./setup-terraform.sh) - Terraform setup script (Linux/Mac)
- [`setup-terraform.bat`](./setup-terraform.bat) - Terraform setup script (Windows)
- [`deploy-infrastructure.sh`](./deploy-infrastructure.sh) - Infrastructure deployment script (Linux/Mac)
- [`deploy-infrastructure.bat`](./deploy-infrastructure.bat) - Infrastructure deployment script (Windows)

---

## 🚀 Quick Start

**Setup Terraform:**
```bash
# Linux/Mac
chmod +x setup-terraform.sh
./setup-terraform.sh

# Windows
setup-terraform.bat
```

**Deploy infrastructure:**
```bash
# Linux/Mac
chmod +x deploy-infrastructure.sh
./deploy-infrastructure.sh

# Windows
deploy-infrastructure.bat
```

**Access monitoring:**
```bash
kubectl -n galaxy port-forward svc/monitoring-grafana 3000:80
# Open http://localhost:3000 (admin/admin123)
```
