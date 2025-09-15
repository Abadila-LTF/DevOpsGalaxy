@echo off

REM DevOps Galaxy - Stage 3 Advanced Kubernetes Networking Cleanup Script (Windows)

echo 🧹 Cleaning up Kubernetes Networking Demo resources...

REM Check if kubectl is available
kubectl version --client >nul 2>&1
if errorlevel 1 (
    echo ❌ kubectl is not installed. Cannot cleanup resources.
    pause
    exit /b 1
)

echo 🗑️  Removing test client pod...
kubectl delete pod curl-client >nul 2>&1

echo 🗑️  Removing network policy...
kubectl delete -f k8s\network-policy.yaml >nul 2>&1

echo 🗑️  Removing headless service...
kubectl delete -f k8s\headless-service.yaml >nul 2>&1

echo 🗑️  Removing any remaining netshoot pods...
kubectl delete pod netshoot >nul 2>&1

echo 🔄 Reverting service to ClusterIP (if changed to NodePort)...
kubectl patch svc galaxy-web -p "{\"spec\":{\"type\":\"ClusterIP\"}}" >nul 2>&1

echo 🔄 Removing session affinity (if set)...
kubectl patch svc galaxy-web -p "{\"spec\":{\"sessionAffinity\":\"None\"}}" >nul 2>&1

REM Wait for resources to be deleted
echo ⏳ Waiting for resources to be deleted...
timeout /t 3 /nobreak >nul

REM Check remaining resources
echo 📋 Remaining networking resources:
kubectl get pods -l run=curl-client 2>nul || echo No curl-client pods found
kubectl get networkpolicies 2>nul || echo No network policies found
kubectl get svc -l app=galaxy-web 2>nul || echo No galaxy-web services found

echo ✅ Networking demo cleanup completed!
echo.
echo 📋 Current galaxy-web resources:
kubectl get deploy,svc,pods -l app=galaxy-web

pause
