@echo off
REM SonicCart Final Verification Script for Windows

echo =========================================
echo SonicCart Final Verification
echo =========================================
echo.

REM Test 1: Server health
echo [1/6] Testing server health...
curl -s http://localhost:8080/health | findstr "ok" >nul
if %errorlevel% equ 0 (
    echo   ✓ Server is running
) else (
    echo   ✗ Server is not running
    pause
    exit /b 1
)

REM Test 2: Get soundscapes
echo [2/6] Testing get soundscapes...
curl -s "http://localhost:8080/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50" | findstr "street_noise" >nul
if %errorlevel% equ 0 (
    echo   ✓ Get soundscapes working
) else (
    echo   ✗ Get soundscapes failed
    pause
    exit /b 1
)

REM Test 3: Create soundscape
echo [3/6] Testing create soundscape...
curl -s -X POST "http://localhost:8080/api/soundscapes/create" -H "Content-Type: application/json" -d "{\"userId\":1,\"latitude\":26.2124,\"longitude\":78.1778,\"label\":\"music\",\"confidence\":0.95,\"decibelLevel\":65.0,\"durationSeconds\":12.0,\"tags\":[\"music\",\"cultural\"]}" | findstr "id" >nul
if %errorlevel% equ 0 (
    echo   ✓ Create soundscape working
) else (
    echo   ✗ Create soundscape failed
    pause
    exit /b 1
)

REM Test 4: Upvote
echo [4/6] Testing upvote...
curl -s -X POST "http://localhost:8080/api/soundscapes/1/upvote" | findstr "success" >nul
if %errorlevel% equ 0 (
    echo   ✓ Upvote working
) else (
    echo   ✗ Upvote failed
    pause
    exit /b 1
)

REM Test 5: Analytics
echo [5/6] Testing analytics...
curl -s "http://localhost:8080/api/analytics/labels" | findstr "street_noise" >nul
if %errorlevel% equ 0 (
    echo   ✓ Analytics working
) else (
    echo   ✗ Analytics failed
    pause
    exit /b 1
)

REM Test 6: Check APK
echo [6/6] Checking APK build...
if exist "D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 5\soniccart_flutter\build\app\outputs\flutter-apk\app-release.apk" (
    echo   ✓ APK built successfully
) else (
    echo   ⏳ APK build still in progress...
)

echo.
echo =========================================
echo Verification Complete
echo =========================================
pause
