@echo off

REM DevOps Galaxy - Stage 4 CI/CD Pipeline Testing Script (Windows)

echo 🧪 Testing CI/CD Pipeline Locally...

REM Check if docker is available
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not installed. Please install Docker first.
    pause
    exit /b 1
)

REM Check if we're in the right directory
if not exist "requirements.txt" (
    echo ❌ Please run this script from the project root directory.
    echo    Expected files: requirements.txt, app.py
    pause
    exit /b 1
)

if not exist "app.py" (
    echo ❌ Please run this script from the project root directory.
    echo    Expected files: requirements.txt, app.py
    pause
    exit /b 1
)

echo 🔍 Step 1: Testing Python Dependencies
echo =====================================

REM Test Python environment
echo 📦 Testing Python environment...
docker run --rm -v "%cd%":/app -w /app python:3.11-slim bash -c "pip install -r requirements.txt && python -c \"import flask, pytest; print('✅ Dependencies installed successfully')\""

if errorlevel 1 (
    echo ❌ Python dependencies test failed!
    pause
    exit /b 1
) else (
    echo ✅ Python dependencies test passed!
)

echo.
echo 🔍 Step 2: Testing Application
echo =============================

REM Test application startup
echo 🚀 Testing application startup...
docker run --rm -v "%cd%":/app -w /app python:3.11-slim bash -c "pip install -r requirements.txt && python -c \"from app import app; print('✅ Application imports successfully')\""

if errorlevel 1 (
    echo ❌ Application test failed!
    pause
    exit /b 1
) else (
    echo ✅ Application test passed!
)

echo.
echo 🔍 Step 3: Testing Docker Build
echo ===============================

REM Test Docker build
echo 🔨 Testing Docker build...
docker build -t devops-galaxy:test .

if errorlevel 1 (
    echo ❌ Docker build test failed!
    pause
    exit /b 1
) else (
    echo ✅ Docker build test passed!
    
    REM Test running the container
    echo 🚀 Testing container startup...
    docker run --rm -d -p 8000:8000 --name test-container devops-galaxy:test
    
    REM Wait for container to start
    timeout /t 5 /nobreak >nul
    
    REM Test health endpoint
    curl -f http://localhost:8000/healthz >nul 2>&1
    if errorlevel 1 (
        echo ❌ Container health check failed!
    ) else (
        echo ✅ Container health check passed!
    )
    
    REM Cleanup
    docker stop test-container >nul 2>&1
    docker rmi devops-galaxy:test >nul 2>&1
)

echo.
echo 🔍 Step 4: Testing Kubernetes Manifests
echo =======================================

REM Test Kubernetes manifests
if exist "..\Stage3\k8s" (
    echo 📋 Testing Kubernetes manifests...
    kubectl apply --dry-run=client -f ..\Stage3\k8s\deployment.yaml
    kubectl apply --dry-run=client -f ..\Stage3\k8s\service.yaml
    
    if errorlevel 1 (
        echo ❌ Kubernetes manifests test failed!
        pause
        exit /b 1
    ) else (
        echo ✅ Kubernetes manifests test passed!
    )
) else (
    echo ⚠️  Kubernetes manifests not found. Skipping K8s test.
)

echo.
echo ✅ All pipeline tests passed!
echo.
echo 🚀 Ready for GitLab CI/CD:
echo   1. Copy full-pipeline\.gitlab-ci.yml to project root
echo   2. Set up GitLab project and variables
echo   3. Push to GitLab to trigger pipeline
echo.
echo 📚 Next steps:
echo   - Set up GitLab project with setup-gitlab.bat
echo   - Push code to trigger CI/CD pipeline
echo   - Monitor pipeline execution in GitLab

pause
