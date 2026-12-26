#!/bin/bash
# RouteMate Backend Launch Script
set -e

echo "============================================"
echo "  RouteMate Server - Launch Script"
echo "============================================"
echo ""

echo "[1/4] Checking Dart installation..."
dart --version
echo ""

echo "[2/4] Installing dependencies..."
cd "d:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 1/routemate_server"
dart pub get
echo ""

echo "[3/4] Running migrations..."
dart bin/main.dart migrate up
echo ""

echo "[4/4] Starting Serverpod server..."
echo "Server will run on http://localhost:8080"
echo "Press Ctrl+C to stop"
echo ""
dart bin/main.dart
