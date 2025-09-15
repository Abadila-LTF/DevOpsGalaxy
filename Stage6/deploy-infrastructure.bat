@echo off

REM DevOps Galaxy - Stage 6 Infrastructure Deployment Script (Windows)

echo 🏗️  Deploying Infrastructure with Terraform...

REM Check if terraform is available
terraform version >nul 2>&1
if errorlevel 1 (
    echo ❌ Terraform is not installed. Please run setup-terraform.bat first.
    pause
    exit /b 1
)

REM Check if kubectl is available
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl is not installed. Please install kubectl first.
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

REM Navigate to terraform directory
cd terraform

echo 🔍 Step 1: Planning Infrastructure Deployment
echo =============================================

REM Plan the deployment
echo 📋 Creating deployment plan...
terraform plan

if errorlevel 1 (
    echo ❌ Terraform plan failed
    pause
    exit /b 1
)

echo.
echo 🔍 Step 2: Applying Infrastructure Configuration
echo ================================================

REM Apply the configuration
echo 🚀 Deploying infrastructure...
terraform apply -auto-approve

if errorlevel 1 (
    echo ❌ Infrastructure deployment failed
    pause
    exit /b 1
) else (
    echo ✅ Infrastructure deployed successfully!
)

echo.
echo 🔍 Step 3: Verifying Deployment
echo ===============================

REM Get outputs
echo 📋 Deployment outputs:
terraform output

REM Verify namespace
for /f "tokens=*" %%i in ('terraform output -raw namespace_name') do set NAMESPACE=%%i
echo.
echo 📋 Verifying namespace: %NAMESPACE%
kubectl get namespace %NAMESPACE%

REM Verify monitoring pods
echo.
echo 📋 Verifying monitoring pods:
kubectl get pods -n %NAMESPACE%

REM Verify services
echo.
echo 📋 Verifying services:
kubectl get svc -n %NAMESPACE%

echo.
echo ✅ Infrastructure deployment completed!
echo.
echo 🌐 Access Information:
echo   Namespace: %NAMESPACE%
echo   Grafana: http://localhost:3000 (admin/admin123)
echo   Prometheus: http://localhost:9090
echo.
echo 🚀 To access services:
echo   kubectl -n %NAMESPACE% port-forward svc/monitoring-grafana 3000:80
echo   kubectl -n %NAMESPACE% port-forward svc/monitoring-prometheus-server 9090:80
echo.
echo 🔍 Useful commands:
echo   terraform state list
echo   terraform destroy
echo   terraform plan -var-file="prod.tfvars"
echo.
echo 📊 Next steps:
echo   1. Access Grafana and explore dashboards
echo   2. Deploy your application to the new namespace
echo   3. Configure monitoring for your application

pause
