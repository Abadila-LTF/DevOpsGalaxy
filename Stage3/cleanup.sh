#!/bin/bash

# DevOps Galaxy - Stage 3 Kubernetes Cleanup Script (Linux/Mac)

echo "🧹 Cleaning up DevOps Galaxy Kubernetes resources..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Cannot cleanup resources."
    exit 1
fi

# Delete application resources
echo "🗑️  Deleting application resources..."
kubectl delete -f k8s/ingress.yaml 2>/dev/null || true
kubectl delete -f k8s/service.yaml 2>/dev/null || true
kubectl delete -f k8s/deployment.yaml 2>/dev/null || true
kubectl delete -f k8s/namespace.yaml 2>/dev/null || true

# Wait for resources to be deleted
echo "⏳ Waiting for resources to be deleted..."
sleep 5

# Check remaining resources
echo "📋 Remaining resources:"
kubectl get pods -l app=galaxy-web 2>/dev/null || echo "No galaxy-web pods found"
kubectl get services -l app=galaxy-web 2>/dev/null || echo "No galaxy-web services found"

echo "✅ Cleanup completed!"
echo ""
echo "🛑 To stop the minikube cluster:"
echo "  minikube stop"
echo ""
echo "🗑️  To delete the minikube cluster:"
echo "  minikube delete"
