@echo off

REM DevOps Galaxy - Stage 0 Setup Script (Windows)

echo 🚀 Setting up DevOps Galaxy - Stage 0...

REM Create virtual environment if it doesn't exist
if not exist "venv" (
    echo 📦 Creating virtual environment...
    python -m venv venv
)

REM Activate virtual environment
echo 🔧 Activating virtual environment...
call venv\Scripts\activate.bat

REM Install dependencies
echo 📥 Installing dependencies...
pip install -r requirements.txt

echo ✅ Setup complete!
echo.
echo To start the application:
echo   venv\Scripts\activate.bat
echo   python app.py
echo.
echo To run tests:
echo   venv\Scripts\activate.bat
echo   pytest -q
echo.
echo 🌌 Welcome to DevOps Galaxy!
pause
