@echo off

REM DevOps Galaxy - Stage 2 Docker Compose Down Script (Windows)

echo 🛑 Stopping DevOps Galaxy services...

REM Stop and remove containers
docker compose down

if errorlevel 1 (
    echo ❌ Failed to stop services. Check the error messages above.
    pause
    exit /b 1
) else (
    echo ✅ Services stopped successfully!
    echo.
    echo 📋 Remaining containers:
    docker ps -a | findstr galaxy || echo No galaxy containers found
    echo.
    echo 💾 Volumes preserved (database data is safe)
    echo.
    echo 🚀 To start services again:
    echo   up.bat
    echo.
    echo 🗑️  To remove everything including volumes:
    echo   docker compose down -v
)

pause
