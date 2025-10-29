# Vaayu Drishti - Backend Test Script
# This script tests all backend endpoints to ensure they're working

Write-Host "===================================" -ForegroundColor Cyan
Write-Host "Vaayu Drishti - Backend API Test" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

$baseUrl = "http://localhost:8090"

# Test 1: Health Check
Write-Host "[1/7] Testing Health Check..." -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get
    Write-Host "✓ Health Check: PASSED" -ForegroundColor Green
    Write-Host "  Status: $($response.status)" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "✗ Health Check: FAILED" -ForegroundColor Red
    Write-Host "  Error: Backend might not be running" -ForegroundColor Red
    Write-Host "  Run: cd backend && .\start_backend.bat" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

# Test 2: Get Diseases
Write-Host "[2/7] Testing Diseases Endpoint..." -ForegroundColor Yellow
try {
    $diseases = Invoke-RestMethod -Uri "$baseUrl/diseases" -Method Get
    Write-Host "✓ Diseases: PASSED" -ForegroundColor Green
    Write-Host "  Found $($diseases.Count) diseases" -ForegroundColor Gray
    if ($diseases.Count -gt 0) {
        Write-Host "  Sample: $($diseases[0].name_en)" -ForegroundColor Gray
    }
    Write-Host ""
} catch {
    Write-Host "✗ Diseases: FAILED" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

# Test 3: Get Fertilizers
Write-Host "[3/7] Testing Fertilizers Endpoint..." -ForegroundColor Yellow
try {
    $fertilizers = Invoke-RestMethod -Uri "$baseUrl/fertilizers" -Method Get
    Write-Host "✓ Fertilizers: PASSED" -ForegroundColor Green
    Write-Host "  Found $($fertilizers.Count) fertilizers" -ForegroundColor Gray
    if ($fertilizers.Count -gt 0) {
        Write-Host "  Sample: $($fertilizers[0].name)" -ForegroundColor Gray
    }
    Write-Host ""
} catch {
    Write-Host "✗ Fertilizers: FAILED" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

# Test 4: Get Suppliers
Write-Host "[4/7] Testing Suppliers Endpoint..." -ForegroundColor Yellow
try {
    $suppliers = Invoke-RestMethod -Uri "$baseUrl/suppliers" -Method Get
    Write-Host "✓ Suppliers: PASSED" -ForegroundColor Green
    Write-Host "  Found $($suppliers.Count) suppliers" -ForegroundColor Gray
    if ($suppliers.Count -gt 0) {
        Write-Host "  Sample: $($suppliers[0].name)" -ForegroundColor Gray
    }
    Write-Host ""
} catch {
    Write-Host "✗ Suppliers: FAILED" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

# Test 5: Check Database
Write-Host "[5/7] Checking Database..." -ForegroundColor Yellow
$dbPath = "backend\vaayu_drishti.db"
if (Test-Path $dbPath) {
    $dbSize = (Get-Item $dbPath).Length / 1KB
    Write-Host "✓ Database: FOUND" -ForegroundColor Green
    Write-Host "  Location: $dbPath" -ForegroundColor Gray
    Write-Host "  Size: $([math]::Round($dbSize, 2)) KB" -ForegroundColor Gray
    Write-Host ""
} else {
    Write-Host "✗ Database: NOT FOUND" -ForegroundColor Red
    Write-Host "  Run: cd backend && python seed_data.py" -ForegroundColor Yellow
    Write-Host ""
}

# Test 6: Check Server Process
Write-Host "[6/7] Checking Server Process..." -ForegroundColor Yellow
$pythonProcesses = Get-Process python -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*server.py*" }
if ($pythonProcesses) {
    Write-Host "✓ Server Process: RUNNING" -ForegroundColor Green
    Write-Host "  Process ID: $($pythonProcesses[0].Id)" -ForegroundColor Gray
    Write-Host ""
} else {
    Write-Host "⚠ Server Process: NOT DETECTED" -ForegroundColor Yellow
    Write-Host "  (Backend might be running but process not found)" -ForegroundColor Gray
    Write-Host ""
}

# Test 7: Port Check
Write-Host "[7/7] Checking Port 8090..." -ForegroundColor Yellow
try {
    $tcpConnection = Test-NetConnection -ComputerName localhost -Port 8090 -WarningAction SilentlyContinue
    if ($tcpConnection.TcpTestSucceeded) {
        Write-Host "✓ Port 8090: OPEN" -ForegroundColor Green
        Write-Host ""
    } else {
        Write-Host "✗ Port 8090: CLOSED" -ForegroundColor Red
        Write-Host ""
    }
} catch {
    Write-Host "⚠ Port Check: SKIPPED" -ForegroundColor Yellow
    Write-Host ""
}

# Summary
Write-Host "===================================" -ForegroundColor Cyan
Write-Host "Test Complete!" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Backend API Documentation:" -ForegroundColor White
Write-Host "http://localhost:8090/docs" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your App API URL:" -ForegroundColor White
Write-Host "http://10.170.150.58:8090" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor White
Write-Host "1. Open http://localhost:8090/docs in browser" -ForegroundColor Gray
Write-Host "2. Run: flutter run" -ForegroundColor Gray
Write-Host "3. Test the app features" -ForegroundColor Gray
Write-Host ""
