@echo off

REM DevOps Galaxy - Stage 6 Terraform Setup Script (Windows)

echo 🏗️  Setting up Terraform for DevOps Galaxy...

REM Check if kubectl is available
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl is not installed. Please install kubectl first.
    pause
    exit /b 1
)

REM Check if helm is available
helm version >nul 2>&1
if errorlevel 1 (
    echo ❌ Helm is not installed. Please install Helm first.
    echo    Visit: https://helm.sh/docs/intro/install/
    pause
    exit /b 1
)

REM Check if cluster is running
kubectl cluster-info >nul 2>&1
if errorlevel 1 (
    echo ❌ Kubernetes cluster is not running. Please start your cluster first.
    pause
    exit /b 1
)

echo 🔧 Step 1: Installing Terraform
echo ===============================

REM Check if terraform is already installed
terraform version >nul 2>&1
if errorlevel 1 (
    echo 📦 Installing Terraform...
    echo    Please install Terraform manually from: https://www.terraform.io/downloads
    echo    Or use Chocolatey: choco install terraform
    echo.
    echo    After installation, run this script again.
    pause
    exit /b 1
) else (
    echo ✅ Terraform is already installed
    terraform version
)

echo.
echo 🔧 Step 2: Verifying Installation
echo =================================

REM Verify terraform installation
terraform version
if errorlevel 1 (
    echo ❌ Terraform installation failed
    pause
    exit /b 1
) else (
    echo ✅ Terraform installed successfully
)

echo.
echo 🔧 Step 3: Checking Prerequisites
echo =================================

REM Check kubectl config
if exist "%USERPROFILE%\.kube\config" (
    echo ✅ Kubernetes config found
    kubectl cluster-info
) else (
    echo ❌ Kubernetes config not found. Please configure kubectl first.
    pause
    exit /b 1
)

REM Check helm repositories
echo 📋 Checking Helm repositories...
helm repo list | findstr prometheus-community >nul 2>&1
if errorlevel 1 (
    echo 📦 Adding Prometheus Helm repository...
    helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
    helm repo update
)

echo.
echo 🔧 Step 4: Initializing Terraform
echo =================================

REM Navigate to terraform directory
cd terraform

REM Initialize terraform
echo 🚀 Initializing Terraform...
terraform init

if errorlevel 1 (
    echo ❌ Terraform initialization failed
    pause
    exit /b 1
) else (
    echo ✅ Terraform initialized successfully
)

echo.
echo 🔧 Step 5: Validating Configuration
echo ==================================

REM Validate terraform configuration
terraform validate

if errorlevel 1 (
    echo ❌ Terraform configuration validation failed
    pause
    exit /b 1
) else (
    echo ✅ Terraform configuration is valid
)

REM Format terraform files
terraform fmt

echo.
echo ✅ Terraform setup completed successfully!
echo.
echo 📚 Next steps:
echo   1. Review the Terraform configuration in the terraform\ directory
echo   2. Run 'terraform plan' to see what will be created
echo   3. Run 'terraform apply' to deploy the infrastructure
echo.
echo 🚀 Quick commands:
echo   cd terraform
echo   terraform plan
echo   terraform apply -auto-approve
echo.
echo 🔍 To deploy to different environments:
echo   terraform apply -var-file="dev.tfvars"
echo   terraform apply -var-file="prod.tfvars"

pause
