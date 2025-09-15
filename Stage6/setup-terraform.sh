#!/bin/bash

# DevOps Galaxy - Stage 6 Terraform Setup Script (Linux/Mac)

echo "🏗️  Setting up Terraform for DevOps Galaxy..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if helm is available
if ! command -v helm &> /dev/null; then
    echo "❌ Helm is not installed. Please install Helm first."
    echo "   macOS: brew install helm"
    echo "   Linux: curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash"
    exit 1
fi

# Check if cluster is running
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Kubernetes cluster is not running. Please start your cluster first."
    exit 1
fi

echo "🔧 Step 1: Installing Terraform"
echo "==============================="

# Check if terraform is already installed
if command -v terraform &> /dev/null; then
    echo "✅ Terraform is already installed"
    terraform version
else
    echo "📦 Installing Terraform..."
    
    # Detect OS and install accordingly
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew &> /dev/null; then
            brew install terraform
        else
            echo "❌ Homebrew not found. Please install Terraform manually:"
            echo "   Visit: https://www.terraform.io/downloads"
            exit 1
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        echo "📥 Downloading Terraform for Linux..."
        wget -O terraform.zip https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
        unzip terraform.zip
        sudo mv terraform /usr/local/bin/
        rm terraform.zip
    else
        echo "❌ Unsupported OS. Please install Terraform manually:"
        echo "   Visit: https://www.terraform.io/downloads"
        exit 1
    fi
fi

echo ""
echo "🔧 Step 2: Verifying Installation"
echo "================================="

# Verify terraform installation
terraform version

if [ $? -eq 0 ]; then
    echo "✅ Terraform installed successfully"
else
    echo "❌ Terraform installation failed"
    exit 1
fi

echo ""
echo "🔧 Step 3: Checking Prerequisites"
echo "================================="

# Check kubectl config
if [ -f ~/.kube/config ]; then
    echo "✅ Kubernetes config found"
    kubectl cluster-info
else
    echo "❌ Kubernetes config not found. Please configure kubectl first."
    exit 1
fi

# Check helm repositories
echo "📋 Checking Helm repositories..."
helm repo list | grep prometheus-community || {
    echo "📦 Adding Prometheus Helm repository..."
    helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
    helm repo update
}

echo ""
echo "🔧 Step 4: Initializing Terraform"
echo "================================="

# Navigate to terraform directory
cd terraform

# Initialize terraform
echo "🚀 Initializing Terraform..."
terraform init

if [ $? -eq 0 ]; then
    echo "✅ Terraform initialized successfully"
else
    echo "❌ Terraform initialization failed"
    exit 1
fi

echo ""
echo "🔧 Step 5: Validating Configuration"
echo "=================================="

# Validate terraform configuration
terraform validate

if [ $? -eq 0 ]; then
    echo "✅ Terraform configuration is valid"
else
    echo "❌ Terraform configuration validation failed"
    exit 1
fi

# Format terraform files
terraform fmt

echo ""
echo "✅ Terraform setup completed successfully!"
echo ""
echo "📚 Next steps:"
echo "  1. Review the Terraform configuration in the terraform/ directory"
echo "  2. Run 'terraform plan' to see what will be created"
echo "  3. Run 'terraform apply' to deploy the infrastructure"
echo ""
echo "🚀 Quick commands:"
echo "  cd terraform"
echo "  terraform plan"
echo "  terraform apply -auto-approve"
echo ""
echo "🔍 To deploy to different environments:"
echo "  terraform apply -var-file='dev.tfvars'"
echo "  terraform apply -var-file='prod.tfvars'"
