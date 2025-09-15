#!/bin/bash

# DevOps Galaxy - Stage 3 Kubernetes Deploy Script (Linux/Mac)

echo "☸️  Deploying DevOps Galaxy to Kubernetes..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if cluster is running
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Kubernetes cluster is not running. Please run ./setup-cluster.sh first."
    exit 1
fi

# Create namespace
echo "📦 Creating namespace..."
kubectl apply -f k8s/namespace.yaml

# Deploy application
echo "🚀 Deploying application..."
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml

# Wait for deployment to be ready
echo "⏳ Waiting for deployment to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/galaxy-web

if [ $? -eq 0 ]; then
    echo "✅ Application deployed successfully!"
    echo ""
    echo "📋 Deployment status:"
    kubectl get deployments
    echo ""
    echo "📋 Pod status:"
    kubectl get pods
    echo ""
    echo "📋 Service status:"
    kubectl get services
    echo ""
    echo "🌐 Access the application:"
    echo "  kubectl port-forward svc/galaxy-web 8080:80"
    echo "  Then visit: http://127.0.0.1:8080/"
    echo ""
    echo "🔍 Useful commands:"
    echo "  kubectl logs -f deployment/galaxy-web"
    echo "  kubectl describe deployment galaxy-web"
    echo "  kubectl scale deployment galaxy-web --replicas=3"
else
    echo "❌ Deployment failed or timed out. Check the status:"
    kubectl get pods
    kubectl describe deployment galaxy-web
    exit 1
fi
