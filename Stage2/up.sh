#!/bin/bash

# DevOps Galaxy - Stage 2 Docker Compose Up Script (Linux/Mac)

echo "🎼 Starting DevOps Galaxy with Docker Compose..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if Docker Compose is available
if ! command -v docker-compose > /dev/null 2>&1 && ! docker compose version > /dev/null 2>&1; then
    echo "❌ Docker Compose is not available. Please install Docker Compose."
    exit 1
fi

# Stop any existing containers
echo "🛑 Stopping any existing containers..."
docker compose down 2>/dev/null || true

# Build and start services
echo "🔨 Building and starting services..."
docker compose up --build -d

if [ $? -eq 0 ]; then
    echo "✅ Services started successfully!"
    echo ""
    echo "🌐 Application is running at:"
    echo "  http://127.0.0.1:8000/"
    echo "  http://127.0.0.1:8000/healthz"
    echo ""
    echo "🗄️  Database is running at:"
    echo "  localhost:5432"
    echo ""
    echo "📋 Running services:"
    docker compose ps
    echo ""
    echo "📝 To view logs:"
    echo "  docker compose logs -f"
    echo ""
    echo "🛑 To stop services:"
    echo "  ./down.sh"
    echo ""
    echo "🔍 To check service status:"
    echo "  docker compose ps"
else
    echo "❌ Failed to start services. Check the error messages above."
    exit 1
fi
