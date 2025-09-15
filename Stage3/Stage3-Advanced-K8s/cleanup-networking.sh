#!/bin/bash

# DevOps Galaxy - Stage 3 Advanced Kubernetes Networking Cleanup Script (Linux/Mac)

echo "🧹 Cleaning up Kubernetes Networking Demo resources..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Cannot cleanup resources."
    exit 1
fi

echo "🗑️  Removing test client pod..."
kubectl delete pod curl-client 2>/dev/null || true

echo "🗑️  Removing network policy..."
kubectl delete -f k8s/network-policy.yaml 2>/dev/null || true

echo "🗑️  Removing headless service..."
kubectl delete -f k8s/headless-service.yaml 2>/dev/null || true

echo "🗑️  Removing any remaining netshoot pods..."
kubectl delete pod netshoot 2>/dev/null || true

echo "🔄 Reverting service to ClusterIP (if changed to NodePort)..."
kubectl patch svc galaxy-web -p '{"spec":{"type":"ClusterIP"}}' 2>/dev/null || true

echo "🔄 Removing session affinity (if set)..."
kubectl patch svc galaxy-web -p '{"spec":{"sessionAffinity":"None"}}' 2>/dev/null || true

# Wait for resources to be deleted
echo "⏳ Waiting for resources to be deleted..."
sleep 3

# Check remaining resources
echo "📋 Remaining networking resources:"
kubectl get pods -l run=curl-client 2>/dev/null || echo "No curl-client pods found"
kubectl get networkpolicies 2>/dev/null || echo "No network policies found"
kubectl get svc -l app=galaxy-web 2>/dev/null || echo "No galaxy-web services found"

echo "✅ Networking demo cleanup completed!"
echo ""
echo "📋 Current galaxy-web resources:"
kubectl get deploy,svc,pods -l app=galaxy-web
