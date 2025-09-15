#!/bin/bash

# DevOps Galaxy - Stage 3 Kubernetes Cluster Setup Script (Linux/Mac)

echo "☸️  Setting up Kubernetes cluster for DevOps Galaxy..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    echo "   Visit: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Check if minikube is installed
if ! command -v minikube &> /dev/null; then
    echo "❌ minikube is not installed. Please install minikube first."
    echo "   macOS: brew install minikube"
    echo "   Linux: https://minikube.sigs.k8s.io/docs/start/"
    exit 1
fi

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Start minikube cluster
echo "🚀 Starting minikube cluster..."
minikube start --driver=docker

if [ $? -eq 0 ]; then
    echo "✅ Minikube cluster started successfully!"
    echo ""
    echo "📋 Cluster information:"
    kubectl get nodes
    echo ""
    echo "🔧 Enable ingress addon..."
    minikube addons enable ingress
    echo ""
    echo "📊 Cluster status:"
    kubectl cluster-info
    echo ""
    echo "🎯 Next steps:"
    echo "  1. Run ./deploy.sh to deploy the application"
    echo "  2. Use kubectl port-forward svc/galaxy-web 8080:80 to access the app"
    echo ""
    echo "🧹 To cleanup later:"
    echo "  ./cleanup.sh"
else
    echo "❌ Failed to start minikube cluster. Check the error messages above."
    exit 1
fi
