@echo off

REM DevOps Galaxy - Stage 1 Docker Build Script (Windows)

echo 🐳 Building Docker image for DevOps Galaxy...

REM Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not running. Please start Docker and try again.
    pause
    exit /b 1
)

REM Build the image
echo 🔨 Building image: devops-galaxy:local
docker build -t devops-galaxy:local .

if errorlevel 1 (
    echo ❌ Build failed. Check the error messages above.
    pause
    exit /b 1
) else (
    echo ✅ Image built successfully!
    echo.
    echo 📋 Available images:
    docker images | findstr devops-galaxy
    echo.
    echo 🚀 To run the container:
    echo   run.bat
    echo.
    echo 🔍 To inspect the image:
    echo   docker history devops-galaxy:local
)

pause
