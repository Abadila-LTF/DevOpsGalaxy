#!/bin/bash

# DevOps Galaxy - Stage 1 Docker Run Script (Linux/Mac)

echo "🐳 Running DevOps Galaxy container..."

# Check if image exists
if ! docker images | grep -q "devops-galaxy.*local"; then
    echo "❌ Image 'devops-galaxy:local' not found. Please run ./build.sh first."
    exit 1
fi

# Check if port 8000 is already in use
if lsof -Pi :8000 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo "⚠️  Port 8000 is already in use. Stopping existing containers..."
    docker stop $(docker ps -q --filter "publish=8000") 2>/dev/null || true
fi

# Run the container
echo "🚀 Starting container on port 8000..."
docker run -d -p 8000:8000 --name devops-galaxy-container devops-galaxy:local

if [ $? -eq 0 ]; then
    echo "✅ Container started successfully!"
    echo ""
    echo "🌐 Application is running at:"
    echo "  http://127.0.0.1:8000/"
    echo "  http://127.0.0.1:8000/healthz"
    echo ""
    echo "📋 Container status:"
    docker ps | grep devops-galaxy
    echo ""
    echo "📝 To view logs:"
    echo "  docker logs devops-galaxy-container"
    echo ""
    echo "🛑 To stop the container:"
    echo "  docker stop devops-galaxy-container"
    echo ""
    echo "🗑️  To remove the container:"
    echo "  docker rm devops-galaxy-container"
else
    echo "❌ Failed to start container. Check the error messages above."
    exit 1
fi
