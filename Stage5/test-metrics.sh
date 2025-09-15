#!/bin/bash

# DevOps Galaxy - Stage 5 Metrics Testing Script (Linux/Mac)

echo "🧪 Testing Observability and Metrics Collection..."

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

echo "🔍 Step 1: Checking Application Deployment"
echo "=========================================="

# Check if galaxy-web deployment exists
if kubectl get deployment galaxy-web &> /dev/null; then
    echo "✅ Galaxy-web deployment found"
    kubectl get deployment galaxy-web
else
    echo "❌ Galaxy-web deployment not found. Please deploy your application first."
    echo "   Run: kubectl apply -f ../Stage3/k8s/deployment.yaml"
    exit 1
fi

echo ""
echo "🔍 Step 2: Testing Metrics Endpoint"
echo "==================================="

# Get pod name
POD_NAME=$(kubectl get pods -l app=galaxy-web -o jsonpath='{.items[0].metadata.name}')

if [ -z "$POD_NAME" ]; then
    echo "❌ No galaxy-web pods found"
    exit 1
fi

echo "📋 Testing metrics endpoint on pod: $POD_NAME"

# Port forward to the pod
kubectl port-forward pod/$POD_NAME 8080:8000 &
PORT_FORWARD_PID=$!

# Wait for port forward to be ready
sleep 3

# Test metrics endpoint
echo "📊 Fetching metrics..."
curl -s http://localhost:8080/metrics | head -20

if [ $? -eq 0 ]; then
    echo "✅ Metrics endpoint is working"
else
    echo "❌ Metrics endpoint test failed"
    kill $PORT_FORWARD_PID 2>/dev/null
    exit 1
fi

echo ""
echo "🔍 Step 3: Generating Traffic"
echo "============================="

echo "🚀 Generating traffic to increase metrics..."

# Generate some traffic
for i in {1..10}; do
    curl -s http://localhost:8080/ > /dev/null
    curl -s http://localhost:8080/healthz > /dev/null
    curl -s http://localhost:8080/whoami > /dev/null
    echo "Request $i completed"
    sleep 1
done

echo "✅ Traffic generation completed"

echo ""
echo "🔍 Step 4: Checking Prometheus Scraping"
echo "======================================="

# Check if ServiceMonitor exists
if kubectl get servicemonitor galaxy-monitor -n monitoring &> /dev/null; then
    echo "✅ ServiceMonitor found"
    kubectl get servicemonitor galaxy-monitor -n monitoring
else
    echo "❌ ServiceMonitor not found. Please apply it:"
    echo "   kubectl apply -f k8s/servicemonitor.yaml"
fi

# Check Prometheus targets
echo ""
echo "📋 Checking Prometheus targets..."
kubectl -n monitoring port-forward svc/monitoring-prometheus-server 9090:80 &
PROMETHEUS_PID=$!

sleep 3

echo "🌐 Prometheus is available at: http://localhost:9090"
echo "   Check targets at: http://localhost:9090/targets"

echo ""
echo "🔍 Step 5: Testing Grafana Dashboard"
echo "===================================="

# Port forward to Grafana
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80 &
GRAFANA_PID=$!

sleep 3

echo "🌐 Grafana is available at: http://localhost:3000"
echo "   Username: admin"
echo "   Password: admin123"

echo ""
echo "✅ Metrics testing completed!"
echo ""
echo "📊 Summary:"
echo "  - Application metrics endpoint: ✅ Working"
echo "  - Traffic generation: ✅ Completed"
echo "  - Prometheus access: http://localhost:9090"
echo "  - Grafana access: http://localhost:3000"
echo ""
echo "🔍 Next steps:"
echo "  1. Open Grafana and explore the Galaxy dashboard"
echo "  2. Check Prometheus targets to ensure scraping is working"
echo "  3. Run more traffic to see metrics update in real-time"
echo ""
echo "🧹 To cleanup port forwards:"
echo "  kill $PORT_FORWARD_PID $PROMETHEUS_PID $GRAFANA_PID"

# Keep port forwards running
echo ""
echo "⏳ Port forwards are running. Press Ctrl+C to stop..."
wait
