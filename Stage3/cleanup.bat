@echo off

REM DevOps Galaxy - Stage 3 Kubernetes Cleanup Script (Windows)

echo 🧹 Cleaning up DevOps Galaxy Kubernetes resources...

REM Check if kubectl is available
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl is not installed. Cannot cleanup resources.
    pause
    exit /b 1
)

REM Delete application resources
echo 🗑️  Deleting application resources...
kubectl delete -f k8s/ingress.yaml >nul 2>&1
kubectl delete -f k8s/service.yaml >nul 2>&1
kubectl delete -f k8s/deployment.yaml >nul 2>&1
kubectl delete -f k8s/namespace.yaml >nul 2>&1

REM Wait for resources to be deleted
echo ⏳ Waiting for resources to be deleted...
timeout /t 5 /nobreak >nul

REM Check remaining resources
echo 📋 Remaining resources:
kubectl get pods -l app=galaxy-web 2>nul || echo No galaxy-web pods found
kubectl get services -l app=galaxy-web 2>nul || echo No galaxy-web services found

echo ✅ Cleanup completed!
echo.
echo 🛑 To stop the minikube cluster:
echo   minikube stop
echo.
echo 🗑️  To delete the minikube cluster:
echo   minikube delete

pause
