Write-Host "========================================" -ForegroundColor Green
Write-Host "Vaayu Drishti Backend - Quick Start" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Check if virtual environment exists
if (-not (Test-Path "venv")) {
    Write-Host "Creating virtual environment..." -ForegroundColor Yellow
    python -m venv venv
    Write-Host ""
}

# Activate virtual environment
Write-Host "Activating virtual environment..." -ForegroundColor Yellow
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
& .\venv\Scripts\Activate.ps1
Write-Host ""

# Check if requirements are installed
$fastapiInstalled = pip show fastapi 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Installing dependencies..." -ForegroundColor Yellow
    pip install -r requirements.txt
    Write-Host ""
}

# Check if database exists
if (-not (Test-Path "vaayu_drishti.db")) {
    Write-Host "Database not found. Initializing..." -ForegroundColor Yellow
    python seed_data.py
    Write-Host ""
}

Write-Host "Starting FastAPI server..." -ForegroundColor Green
Write-Host "Server will be available at:" -ForegroundColor Cyan
Write-Host "  - Local: http://127.0.0.1:8091" -ForegroundColor Cyan
Write-Host "  - Network: http://10.170.150.58:8091" -ForegroundColor Cyan
Write-Host "API Documentation: http://127.0.0.1:8091/docs" -ForegroundColor Cyan
Write-Host ""

python server.py

