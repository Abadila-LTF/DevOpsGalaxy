@echo off

REM DevOps Galaxy - Stage 2 Docker Compose Up Script (Windows)

echo 🎼 Starting DevOps Galaxy with Docker Compose...

REM Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not running. Please start Docker and try again.
    pause
    exit /b 1
)

REM Check if Docker Compose is available
docker compose version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose is not available. Please install Docker Compose.
    pause
    exit /b 1
)

REM Stop any existing containers
echo 🛑 Stopping any existing containers...
docker compose down >nul 2>&1

REM Build and start services
echo 🔨 Building and starting services...
docker compose up --build -d

if errorlevel 1 (
    echo ❌ Failed to start services. Check the error messages above.
    pause
    exit /b 1
) else (
    echo ✅ Services started successfully!
    echo.
    echo 🌐 Application is running at:
    echo   http://127.0.0.1:8000/
    echo   http://127.0.0.1:8000/healthz
    echo.
    echo 🗄️  Database is running at:
    echo   localhost:5432
    echo.
    echo 📋 Running services:
    docker compose ps
    echo.
    echo 📝 To view logs:
    echo   docker compose logs -f
    echo.
    echo 🛑 To stop services:
    echo   down.bat
    echo.
    echo 🔍 To check service status:
    echo   docker compose ps
)

pause
