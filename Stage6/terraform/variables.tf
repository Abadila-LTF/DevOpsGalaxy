variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "namespace_name" {
  description = "Kubernetes namespace name"
  type        = string
  default     = "galaxy"
  
  validation {
    condition     = can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", var.namespace_name))
    error_message = "Namespace name must be a valid Kubernetes name (lowercase alphanumeric and hyphens only)."
  }
}

variable "monitoring_chart_version" {
  description = "Version of the kube-prometheus-stack chart"
  type        = string
  default     = "62.7.0"
}

variable "enable_monitoring" {
  description = "Whether to install the monitoring stack"
  type        = bool
  default     = true
}

variable "grafana_admin_password" {
  description = "Grafana admin password"
  type        = string
  default     = "admin123"
  sensitive   = true
}
