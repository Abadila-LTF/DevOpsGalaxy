#!/bin/bash

# DevOps Galaxy - Stage 2 Docker Compose Down Script (Linux/Mac)

echo "🛑 Stopping DevOps Galaxy services..."

# Stop and remove containers
docker compose down

if [ $? -eq 0 ]; then
    echo "✅ Services stopped successfully!"
    echo ""
    echo "📋 Remaining containers:"
    docker ps -a | grep galaxy || echo "No galaxy containers found"
    echo ""
    echo "💾 Volumes preserved (database data is safe)"
    echo ""
    echo "🚀 To start services again:"
    echo "  ./up.sh"
    echo ""
    echo "🗑️  To remove everything including volumes:"
    echo "  docker compose down -v"
else
    echo "❌ Failed to stop services. Check the error messages above."
    exit 1
fi
