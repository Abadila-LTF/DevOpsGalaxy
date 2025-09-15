#!/bin/bash

# DevOps Galaxy - Stage 5 Observability Setup Script (Linux/Mac)

echo "👁️  Setting up Observability Stack for DevOps Galaxy..."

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

echo "🔧 Step 1: Adding Prometheus Helm Repository"
echo "============================================"

# Add Prometheus Helm repository
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

echo "✅ Prometheus Helm repository added and updated"

echo ""
echo "🔧 Step 2: Creating Monitoring Namespace"
echo "========================================"

# Create monitoring namespace
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

echo "✅ Monitoring namespace created"

echo ""
echo "🔧 Step 3: Installing Prometheus and Grafana"
echo "============================================"

# Install kube-prometheus-stack
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --set grafana.adminPassword=admin123 \
  --set grafana.service.type=NodePort \
  --set grafana.service.nodePort=30000 \
  --wait

if [ $? -eq 0 ]; then
    echo "✅ Prometheus and Grafana installed successfully"
else
    echo "❌ Failed to install monitoring stack"
    exit 1
fi

echo ""
echo "🔧 Step 4: Applying ServiceMonitor and Alerts"
echo "============================================="

# Apply ServiceMonitor
kubectl apply -f k8s/servicemonitor.yaml

# Apply Prometheus rules
kubectl apply -f k8s/prometheus-rule.yaml

# Apply Grafana dashboard
kubectl apply -f k8s/grafana-dashboard.yaml

echo "✅ ServiceMonitor, alerts, and dashboard configured"

echo ""
echo "🔧 Step 5: Verifying Installation"
echo "================================="

# Wait for pods to be ready
echo "⏳ Waiting for monitoring pods to be ready..."
kubectl wait --for=condition=Ready pod -l app.kubernetes.io/name=prometheus -n monitoring --timeout=300s
kubectl wait --for=condition=Ready pod -l app.kubernetes.io/name=grafana -n monitoring --timeout=300s

# Show pod status
echo "📋 Monitoring pods status:"
kubectl get pods -n monitoring

echo ""
echo "📋 Services status:"
kubectl get svc -n monitoring

echo ""
echo "✅ Observability stack setup completed!"
echo ""
echo "🌐 Access URLs:"
echo "  Grafana: http://localhost:3000 (admin/admin123)"
echo "  Prometheus: http://localhost:9090"
echo ""
echo "🚀 To access services:"
echo "  kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80"
echo "  kubectl -n monitoring port-forward svc/monitoring-prometheus-server 9090:80"
echo ""
echo "📊 Next steps:"
echo "  1. Deploy your application with metrics endpoint"
echo "  2. Access Grafana and explore the Galaxy dashboard"
echo "  3. Generate traffic to see metrics in real-time"
echo ""
echo "🧪 To test metrics:"
echo "  ./test-metrics.sh"
