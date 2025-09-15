@echo off

REM DevOps Galaxy - Stage 5 Metrics Testing Script (Windows)

echo 🧪 Testing Observability and Metrics Collection...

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

echo 🔍 Step 1: Checking Application Deployment
echo ==========================================

REM Check if galaxy-web deployment exists
kubectl get deployment galaxy-web >nul 2>&1
if errorlevel 1 (
    echo ❌ Galaxy-web deployment not found. Please deploy your application first.
    echo    Run: kubectl apply -f ..\Stage3\k8s\deployment.yaml
    pause
    exit /b 1
) else (
    echo ✅ Galaxy-web deployment found
    kubectl get deployment galaxy-web
)

echo.
echo 🔍 Step 2: Testing Metrics Endpoint
echo ===================================

REM Get pod name
for /f "tokens=*" %%i in ('kubectl get pods -l app=galaxy-web -o jsonpath="{.items[0].metadata.name}"') do set POD_NAME=%%i

if "%POD_NAME%"=="" (
    echo ❌ No galaxy-web pods found
    pause
    exit /b 1
)

echo 📋 Testing metrics endpoint on pod: %POD_NAME%

REM Port forward to the pod
start /b kubectl port-forward pod/%POD_NAME% 8080:8000

REM Wait for port forward to be ready
timeout /t 3 /nobreak >nul

REM Test metrics endpoint
echo 📊 Fetching metrics...
curl -s http://localhost:8080/metrics | findstr /C:"http_requests_total" /C:"http_request_duration"

if errorlevel 1 (
    echo ❌ Metrics endpoint test failed
    pause
    exit /b 1
) else (
    echo ✅ Metrics endpoint is working
)

echo.
echo 🔍 Step 3: Generating Traffic
echo =============================

echo 🚀 Generating traffic to increase metrics...

REM Generate some traffic
for /L %%i in (1,1,10) do (
    curl -s http://localhost:8080/ >nul
    curl -s http://localhost:8080/healthz >nul
    curl -s http://localhost:8080/whoami >nul
    echo Request %%i completed
    timeout /t 1 /nobreak >nul
)

echo ✅ Traffic generation completed

echo.
echo 🔍 Step 4: Checking Prometheus Scraping
echo =======================================

REM Check if ServiceMonitor exists
kubectl get servicemonitor galaxy-monitor -n monitoring >nul 2>&1
if errorlevel 1 (
    echo ❌ ServiceMonitor not found. Please apply it:
    echo    kubectl apply -f k8s\servicemonitor.yaml
) else (
    echo ✅ ServiceMonitor found
    kubectl get servicemonitor galaxy-monitor -n monitoring
)

echo.
echo 🔍 Step 5: Testing Grafana Dashboard
echo ====================================

echo 🌐 Starting port forwards for monitoring services...
echo.
echo 📊 Access URLs:
echo   Prometheus: http://localhost:9090
echo   Grafana: http://localhost:3000
echo.
echo 🔑 Grafana credentials:
echo   Username: admin
echo   Password: admin123
echo.
echo 🚀 To start port forwards manually:
echo   kubectl -n monitoring port-forward svc/monitoring-prometheus-server 9090:80
echo   kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80
echo.
echo ✅ Metrics testing completed!
echo.
echo 📊 Summary:
echo   - Application metrics endpoint: ✅ Working
echo   - Traffic generation: ✅ Completed
echo   - Prometheus access: http://localhost:9090
echo   - Grafana access: http://localhost:3000
echo.
echo 🔍 Next steps:
echo   1. Open Grafana and explore the Galaxy dashboard
echo   2. Check Prometheus targets to ensure scraping is working
echo   3. Run more traffic to see metrics update in real-time

pause
