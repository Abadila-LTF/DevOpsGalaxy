@echo off

REM DevOps Galaxy - Stage 1 Docker Run Script (Windows)

echo 🐳 Running DevOps Galaxy container...

REM Check if image exists
docker images | findstr "devops-galaxy.*local" >nul 2>&1
if errorlevel 1 (
    echo ❌ Image 'devops-galaxy:local' not found. Please run build.bat first.
    pause
    exit /b 1
)

REM Stop any existing containers on port 8000
echo ⚠️  Checking for existing containers on port 8000...
for /f "tokens=1" %%i in ('docker ps -q --filter "publish=8000" 2^>nul') do (
    echo Stopping existing container %%i...
    docker stop %%i >nul 2>&1
)

REM Run the container
echo 🚀 Starting container on port 8000...
docker run -d -p 8000:8000 --name devops-galaxy-container devops-galaxy:local

if errorlevel 1 (
    echo ❌ Failed to start container. Check the error messages above.
    pause
    exit /b 1
) else (
    echo ✅ Container started successfully!
    echo.
    echo 🌐 Application is running at:
    echo   http://127.0.0.1:8000/
    echo   http://127.0.0.1:8000/healthz
    echo.
    echo 📋 Container status:
    docker ps | findstr devops-galaxy
    echo.
    echo 📝 To view logs:
    echo   docker logs devops-galaxy-container
    echo.
    echo 🛑 To stop the container:
    echo   docker stop devops-galaxy-container
    echo.
    echo 🗑️  To remove the container:
    echo   docker rm devops-galaxy-container
)

pause
