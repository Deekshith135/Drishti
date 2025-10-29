@echo off
echo ========================================
echo Vaayu Drishti Backend - Quick Start
echo ========================================
echo.

REM Check if virtual environment exists
if not exist "venv" (
    echo Creating virtual environment...
    python -m venv venv
    echo.
)

REM Activate virtual environment
echo Activating virtual environment...
call venv\Scripts\activate
echo.

REM Check if requirements are installed
pip show fastapi >nul 2>&1
if errorlevel 1 (
    echo Installing dependencies...
    pip install -r requirements.txt
    echo.
)

REM Check if database exists
if not exist "vaayu_drishti.db" (
    echo Database not found. Initializing...
    python seed_data.py
    echo.
)

echo Starting FastAPI server...
echo Server will be available at: http://localhost:8091
echo API Documentation: http://localhost:8091/docs
echo.
python server.py
