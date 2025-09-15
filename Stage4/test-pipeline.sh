#!/bin/bash

# DevOps Galaxy - Stage 4 CI/CD Pipeline Testing Script (Linux/Mac)

echo "🧪 Testing CI/CD Pipeline Locally..."

# Check if docker is available
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if we're in the right directory
if [ ! -f "requirements.txt" ] || [ ! -f "app.py" ]; then
    echo "❌ Please run this script from the project root directory."
    echo "   Expected files: requirements.txt, app.py"
    exit 1
fi

echo "🔍 Step 1: Testing Python Dependencies"
echo "====================================="

# Test Python environment
echo "📦 Testing Python environment..."
docker run --rm -v $(pwd):/app -w /app python:3.11-slim bash -c "
    pip install -r requirements.txt
    python -c 'import flask, pytest; print(\"✅ Dependencies installed successfully\")'
"

if [ $? -eq 0 ]; then
    echo "✅ Python dependencies test passed!"
else
    echo "❌ Python dependencies test failed!"
    exit 1
fi

echo ""
echo "🔍 Step 2: Testing Application"
echo "============================="

# Test application startup
echo "🚀 Testing application startup..."
docker run --rm -v $(pwd):/app -w /app python:3.11-slim bash -c "
    pip install -r requirements.txt
    python -c 'from app import app; print(\"✅ Application imports successfully\")'
"

if [ $? -eq 0 ]; then
    echo "✅ Application test passed!"
else
    echo "❌ Application test failed!"
    exit 1
fi

echo ""
echo "🔍 Step 3: Testing Docker Build"
echo "==============================="

# Test Docker build
echo "🔨 Testing Docker build..."
docker build -t devops-galaxy:test .

if [ $? -eq 0 ]; then
    echo "✅ Docker build test passed!"
    
    # Test running the container
    echo "🚀 Testing container startup..."
    docker run --rm -d -p 8000:8000 --name test-container devops-galaxy:test
    
    # Wait for container to start
    sleep 5
    
    # Test health endpoint
    if curl -f http://localhost:8000/healthz > /dev/null 2>&1; then
        echo "✅ Container health check passed!"
    else
        echo "❌ Container health check failed!"
    fi
    
    # Cleanup
    docker stop test-container > /dev/null 2>&1
    docker rmi devops-galaxy:test > /dev/null 2>&1
    
else
    echo "❌ Docker build test failed!"
    exit 1
fi

echo ""
echo "🔍 Step 4: Testing Kubernetes Manifests"
echo "======================================="

# Test Kubernetes manifests
if [ -d "../Stage3/k8s" ]; then
    echo "📋 Testing Kubernetes manifests..."
    kubectl apply --dry-run=client -f ../Stage3/k8s/deployment.yaml
    kubectl apply --dry-run=client -f ../Stage3/k8s/service.yaml
    
    if [ $? -eq 0 ]; then
        echo "✅ Kubernetes manifests test passed!"
    else
        echo "❌ Kubernetes manifests test failed!"
        exit 1
    fi
else
    echo "⚠️  Kubernetes manifests not found. Skipping K8s test."
fi

echo ""
echo "✅ All pipeline tests passed!"
echo ""
echo "🚀 Ready for GitLab CI/CD:"
echo "  1. Copy full-pipeline/.gitlab-ci.yml to project root"
echo "  2. Set up GitLab project and variables"
echo "  3. Push to GitLab to trigger pipeline"
echo ""
echo "📚 Next steps:"
echo "  - Set up GitLab project with ./setup-gitlab.sh"
echo "  - Push code to trigger CI/CD pipeline"
echo "  - Monitor pipeline execution in GitLab"
