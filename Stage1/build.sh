#!/bin/bash

# DevOps Galaxy - Stage 1 Docker Build Script (Linux/Mac)

echo "🐳 Building Docker image for DevOps Galaxy..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Build the image
echo "🔨 Building image: devops-galaxy:local"
docker build -t devops-galaxy:local .

if [ $? -eq 0 ]; then
    echo "✅ Image built successfully!"
    echo ""
    echo "📋 Available images:"
    docker images | grep devops-galaxy
    echo ""
    echo "🚀 To run the container:"
    echo "  ./run.sh"
    echo ""
    echo "🔍 To inspect the image:"
    echo "  docker history devops-galaxy:local"
else
    echo "❌ Build failed. Check the error messages above."
    exit 1
fi
