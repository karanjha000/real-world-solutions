@echo off
REM DishDecide - Serverpod Cloud Deployment Script
REM Usage: deploy.bat [environment]
REM   environment: dev (default) or prod

set ENV=%1
if "%ENV%"=="" set ENV=dev

echo ========================================
echo DishDecide Serverpod Deployment
echo Environment: %ENV%
echo ========================================

REM Check Serverpod CLI
where serverpod >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Serverpod CLI not found. Install with: dart pub global activate serverpod_cli
    pause
    exit /b 1
)

echo [1/4] Logging in to Serverpod Cloud...
serverpod login

echo [2/4] Building server...
cd dishdecide_server
dart pub get

echo [3/4] Deploying to Serverpod Cloud...
serverpod deploy --environment %ENV%

echo [4/4] Deployment complete!
echo.
echo Next steps:
echo   1. Set DB_HOST, DB_NAME, DB_USER, DB_PASSWORD in Serverpod Cloud dashboard
echo   2. Update dishdecide_client/lib/core/api/api_client.dart with production URL
echo   3. Build and deploy the Flutter app
echo.
pause
