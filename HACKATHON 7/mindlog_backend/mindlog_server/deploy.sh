#!/bin/bash
# Deployment script for Serverpod Cloud
# Usage: ./deploy.sh [environment]
# Environment: dev (default), staging, prod

set -e

ENV=${1:-dev}
echo "Deploying MindLog backend to Serverpod Cloud ($ENV)..."

# Build the backend
echo "Building backend..."
cd "$(dirname "$0")"
dart pub get
dart run bin/main.dart --generate

# Generate Serverpod client code
echo "Generating Serverpod protocol..."
dart run serverpod generate

# Deploy to Serverpod Cloud
echo "Deploying to Serverpod Cloud..."
serverpod cloud deploy \
  --project mindlog-hackathon \
  --environment "$ENV" \
  --config config/config.json

echo "Deployment complete!"
echo "API endpoint: https://mindlog-server.serverpod.cloud"
