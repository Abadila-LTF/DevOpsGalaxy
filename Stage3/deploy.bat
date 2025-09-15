@echo off

REM DevOps Galaxy - Stage 3 Kubernetes Deploy Script (Windows)

echo ☸️  Deploying DevOps Galaxy to Kubernetes...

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
    echo ❌ Kubernetes cluster is not running. Please run setup-cluster.bat first.
    pause
    exit /b 1
)

REM Create namespace
echo 📦 Creating namespace...
kubectl apply -f k8s/namespace.yaml

REM Deploy application
echo 🚀 Deploying application...
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml

REM Wait for deployment to be ready
echo ⏳ Waiting for deployment to be ready...
kubectl wait --for=condition=available --timeout=300s deployment/galaxy-web

if errorlevel 1 (
    echo ❌ Deployment failed or timed out. Check the status:
    kubectl get pods
    kubectl describe deployment galaxy-web
    pause
    exit /b 1
) else (
    echo ✅ Application deployed successfully!
    echo.
    echo 📋 Deployment status:
    kubectl get deployments
    echo.
    echo 📋 Pod status:
    kubectl get pods
    echo.
    echo 📋 Service status:
    kubectl get services
    echo.
    echo 🌐 Access the application:
    echo   kubectl port-forward svc/galaxy-web 8080:80
    echo   Then visit: http://127.0.0.1:8080/
    echo.
    echo 🔍 Useful commands:
    echo   kubectl logs -f deployment/galaxy-web
    echo   kubectl describe deployment galaxy-web
    echo   kubectl scale deployment galaxy-web --replicas=3
)

pause
