@echo off
REM SonicCart Server Test Script for Windows

set BASE_URL=http://localhost:8080
set PASSED=0
set FAILED=0

echo =========================================
echo SonicCart API Test Suite
echo =========================================
echo.

REM Test 1: Health check
echo [1/5] Testing health endpoint...
curl -s -o NUL -w "%%{http_code}" %BASE_URL%/health > temp_code.txt
set /p RESPONSE=<temp_code.txt
if "%RESPONSE%"=="200" (
    echo   ✓ Health check passed
    set /a PASSED+=1
) else (
    echo   ✗ Health check failed (HTTP %RESPONSE%)
    set /a FAILED+=1
)

REM Test 2: Get soundscapes
echo [2/5] Testing get soundscapes...
curl -s -o NUL -w "%%{http_code}" "%BASE_URL%/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50" > temp_code.txt
set /p RESPONSE=<temp_code.txt
if "%RESPONSE%"=="200" (
    echo   ✓ Get soundscapes passed
    set /a PASSED+=1
) else (
    echo   ✗ Get soundscapes failed (HTTP %RESPONSE%)
    set /a FAILED+=1
)

REM Test 3: Create soundscape
echo [3/5] Testing create soundscape...
curl -s -X POST "%BASE_URL%/api/soundscapes/create" -H "Content-Type: application/json" -d "{\"userId\":1,\"latitude\":26.2124,\"longitude\":78.1778,\"label\":\"test\",\"confidence\":0.9,\"decibelLevel\":60.0,\"durationSeconds\":10.0,\"tags\":[\"test\"]}" -o NUL -w "%%{http_code}" > temp_code.txt
set /p RESPONSE=<temp_code.txt
if "%RESPONSE%"=="200" (
    echo   ✓ Create soundscape passed
    set /a PASSED+=1
) else (
    echo   ✗ Create soundscape failed (HTTP %RESPONSE%)
    set /a FAILED+=1
)

REM Test 4: Upvote soundscape
echo [4/5] Testing upvote soundscape...
curl -s -X POST "%BASE_URL%/api/soundscapes/1/upvote" -o NUL -w "%%{http_code}" > temp_code.txt
set /p RESPONSE=<temp_code.txt
if "%RESPONSE%"=="200" (
    echo   ✓ Upvote soundscape passed
    set /a PASSED+=1
) else (
    echo   ✗ Upvote soundscape failed (HTTP %RESPONSE%)
    set /a FAILED+=1
)

REM Test 5: Get analytics
echo [5/5] Testing analytics endpoint...
curl -s -o NUL -w "%%{http_code}" "%BASE_URL%/api/analytics/labels" > temp_code.txt
set /p RESPONSE=<temp_code.txt
if "%RESPONSE%"=="200" (
    echo   ✓ Analytics endpoint passed
    set /a PASSED+=1
) else (
    echo   ✗ Analytics endpoint failed (HTTP %RESPONSE%)
    set /a FAILED+=1
)

echo.
echo =========================================
echo Test Results: %PASSED% passed, %FAILED% failed
echo =========================================

del temp_code.txt

if %FAILED%==0 (
    echo All tests passed!
    exit /b 0
) else (
    echo Some tests failed!
    exit /b 1
)
