@echo off
REM Deployment script for Windows - Serverpod Cloud
REM Usage: deploy.bat [environment]

set ENV=%1%
if "%ENV%"=="" set ENV=dev

echo Deploying MindLog backend to Serverpod Cloud (%ENV%)...

cd /d "%~dp0"

echo Building backend...
dart pub get
dart run bin\main.dart --generate

echo Generating Serverpod protocol...
dart run serverpod generate

echo Deploying to Serverpod Cloud...
serverpod cloud deploy --project mindlog-hackathon --environment %ENV% --config config\config.json

echo Deployment complete!
echo API endpoint: https://mindlog-server.serverpod.cloud
