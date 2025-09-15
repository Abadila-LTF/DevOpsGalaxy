@echo off

REM DevOps Galaxy - Stage 5 Observability Setup Script (Windows)

echo 👁️  Setting up Observability Stack for DevOps Galaxy...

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

echo 🔧 Step 1: Adding Prometheus Helm Repository
echo ============================================

REM Add Prometheus Helm repository
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

echo ✅ Prometheus Helm repository added and updated

echo.
echo 🔧 Step 2: Creating Monitoring Namespace
echo ========================================

REM Create monitoring namespace
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

echo ✅ Monitoring namespace created

echo.
echo 🔧 Step 3: Installing Prometheus and Grafana
echo ============================================

REM Install kube-prometheus-stack
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack --namespace monitoring --set grafana.adminPassword=admin123 --set grafana.service.type=NodePort --set grafana.service.nodePort=30000 --wait

if errorlevel 1 (
    echo ❌ Failed to install monitoring stack
    pause
    exit /b 1
) else (
    echo ✅ Prometheus and Grafana installed successfully
)

echo.
echo 🔧 Step 4: Applying ServiceMonitor and Alerts
echo =============================================

REM Apply ServiceMonitor
kubectl apply -f k8s\servicemonitor.yaml

REM Apply Prometheus rules
kubectl apply -f k8s\prometheus-rule.yaml

REM Apply Grafana dashboard
kubectl apply -f k8s\grafana-dashboard.yaml

echo ✅ ServiceMonitor, alerts, and dashboard configured

echo.
echo 🔧 Step 5: Verifying Installation
echo =================================

REM Wait for pods to be ready
echo ⏳ Waiting for monitoring pods to be ready...
kubectl wait --for=condition=Ready pod -l app.kubernetes.io/name=prometheus -n monitoring --timeout=300s
kubectl wait --for=condition=Ready pod -l app.kubernetes.io/name=grafana -n monitoring --timeout=300s

REM Show pod status
echo 📋 Monitoring pods status:
kubectl get pods -n monitoring

echo.
echo 📋 Services status:
kubectl get svc -n monitoring

echo.
echo ✅ Observability stack setup completed!
echo.
echo 🌐 Access URLs:
echo   Grafana: http://localhost:3000 (admin/admin123)
echo   Prometheus: http://localhost:9090
echo.
echo 🚀 To access services:
echo   kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80
echo   kubectl -n monitoring port-forward svc/monitoring-prometheus-server 9090:80
echo.
echo 📊 Next steps:
echo   1. Deploy your application with metrics endpoint
echo   2. Access Grafana and explore the Galaxy dashboard
echo   3. Generate traffic to see metrics in real-time
echo.
echo 🧪 To test metrics:
echo   test-metrics.bat

pause
