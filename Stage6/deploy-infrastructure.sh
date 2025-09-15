#!/bin/bash

# DevOps Galaxy - Stage 6 Infrastructure Deployment Script (Linux/Mac)

echo "🏗️  Deploying Infrastructure with Terraform..."

# Check if terraform is available
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform is not installed. Please run ./setup-terraform.sh first."
    exit 1
fi

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if cluster is running
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Kubernetes cluster is not running. Please start your cluster first."
    exit 1
fi

# Navigate to terraform directory
cd terraform

echo "🔍 Step 1: Planning Infrastructure Deployment"
echo "============================================="

# Plan the deployment
echo "📋 Creating deployment plan..."
terraform plan

if [ $? -ne 0 ]; then
    echo "❌ Terraform plan failed"
    exit 1
fi

echo ""
echo "🔍 Step 2: Applying Infrastructure Configuration"
echo "================================================"

# Apply the configuration
echo "🚀 Deploying infrastructure..."
terraform apply -auto-approve

if [ $? -eq 0 ]; then
    echo "✅ Infrastructure deployed successfully!"
else
    echo "❌ Infrastructure deployment failed"
    exit 1
fi

echo ""
echo "🔍 Step 3: Verifying Deployment"
echo "==============================="

# Get outputs
echo "📋 Deployment outputs:"
terraform output

# Verify namespace
NAMESPACE=$(terraform output -raw namespace_name)
echo ""
echo "📋 Verifying namespace: $NAMESPACE"
kubectl get namespace $NAMESPACE

# Verify monitoring pods
echo ""
echo "📋 Verifying monitoring pods:"
kubectl get pods -n $NAMESPACE

# Verify services
echo ""
echo "📋 Verifying services:"
kubectl get svc -n $NAMESPACE

echo ""
echo "✅ Infrastructure deployment completed!"
echo ""
echo "🌐 Access Information:"
echo "  Namespace: $NAMESPACE"
echo "  Grafana: http://localhost:3000 (admin/admin123)"
echo "  Prometheus: http://localhost:9090"
echo ""
echo "🚀 To access services:"
echo "  kubectl -n $NAMESPACE port-forward svc/monitoring-grafana 3000:80"
echo "  kubectl -n $NAMESPACE port-forward svc/monitoring-prometheus-server 9090:80"
echo ""
echo "🔍 Useful commands:"
echo "  terraform state list"
echo "  terraform destroy"
echo "  terraform plan -var-file='prod.tfvars'"
echo ""
echo "📊 Next steps:"
echo "  1. Access Grafana and explore dashboards"
echo "  2. Deploy your application to the new namespace"
echo "  3. Configure monitoring for your application"
