@echo off

REM DevOps Galaxy - Stage 3 Kubernetes Cluster Setup Script (Windows)

echo ☸️  Setting up Kubernetes cluster for DevOps Galaxy...

REM Check if kubectl is installed
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl is not installed. Please install kubectl first.
    echo    Visit: https://kubernetes.io/docs/tasks/tools/
    pause
    exit /b 1
)

REM Check if minikube is installed
minikube version >nul 2>&1
if errorlevel 1 (
    echo ❌ minikube is not installed. Please install minikube first.
    echo    Visit: https://minikube.sigs.k8s.io/docs/start/
    pause
    exit /b 1
)

REM Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not running. Please start Docker and try again.
    pause
    exit /b 1
)

REM Start minikube cluster
echo 🚀 Starting minikube cluster...
minikube start --driver=docker

if errorlevel 1 (
    echo ❌ Failed to start minikube cluster. Check the error messages above.
    pause
    exit /b 1
) else (
    echo ✅ Minikube cluster started successfully!
    echo.
    echo 📋 Cluster information:
    kubectl get nodes
    echo.
    echo 🔧 Enable ingress addon...
    minikube addons enable ingress
    echo.
    echo 📊 Cluster status:
    kubectl cluster-info
    echo.
    echo 🎯 Next steps:
    echo   1. Run deploy.bat to deploy the application
    echo   2. Use kubectl port-forward svc/galaxy-web 8080:80 to access the app
    echo.
    echo 🧹 To cleanup later:
    echo   cleanup.bat
)

pause
