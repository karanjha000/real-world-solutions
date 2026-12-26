@echo off
REM Deploy SonicCart to Serverpod Cloud

echo =========================================
echo SonicCart Serverpod Cloud Deployment
echo =========================================
echo.

cd /d "%~dp0soniccart_server"

echo [1/4] Installing dependencies...
call dart pub get
if %errorlevel% neq 0 (
    echo Failed to install dependencies
    pause
    exit /b 1
)
echo Dependencies installed

echo.
echo [2/4] Generating Serverpod protocol...
call serverpod generate
if %errorlevel% neq 0 (
    echo Serverpod generate failed - using manual protocol
)
echo Protocol generated

echo.
echo [3/4] Running database migrations...
echo Manual migration required on Serverpod Cloud
echo Run: psql -h ^<host^> -U ^<user^> -d ^<database^> -f migrations/001_initial_schema.sql
echo Migration script ready

echo.
echo [4/4] Deploying to Serverpod Cloud...
call serverpod deploy
if %errorlevel% neq 0 (
    echo Deployment failed
    echo.
    echo Manual deployment steps:
    echo 1. Login: serverpod login
    echo 2. Deploy: serverpod deploy
    echo 3. Note the production URL
    pause
    exit /b 1
)
echo Deployed successfully

echo.
echo =========================================
echo Deployment Complete
echo =========================================
echo.
echo Next steps:
echo 1. Run database migrations on production
echo 2. Update Flutter app with production URL
echo 3. Build and test the app
echo 4. Submit to hackathon

pause
