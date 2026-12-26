#!/bin/bash
# RouteMate - Complete Build and Test Script for Linux/Mac

set -e

PROJECT_ROOT="d:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 1"
FLUTTER_DIR="$PROJECT_ROOT/routemate_flutter"
SERVER_DIR="$PROJECT_ROOT/routemate_server"

echo "============================================"
echo "  RouteMate - Full Build and Test"
echo "============================================"
echo ""

# Check Flutter
echo "[1/6] Checking Flutter..."
if ! command -v flutter &> /dev/null; then
    echo "ERROR: Flutter not found in PATH"
    exit 1
fi
flutter --version
echo ""

# Check Dart
echo "[2/6] Checking Dart..."
if ! command -v dart &> /dev/null; then
    echo "ERROR: Dart not found in PATH"
    exit 1
fi
dart --version
echo ""

# Flutter pub get
echo "[3/6] Installing Flutter dependencies..."
cd "$FLUTTER_DIR"
flutter pub get
echo ""

# Flutter analyze
echo "[4/6] Running Flutter analyze..."
flutter analyze
echo ""

# Flutter test
echo "[5/6] Running tests..."
flutter test
echo ""

# Build APK
echo "[6/6] Building release APK..."
flutter build apk --release
echo ""

echo "============================================"
echo "  BUILD COMPLETE"
echo "============================================"
echo "APK: $FLUTTER_DIR/build/app/outputs/flutter-apk/app-release.apk"
echo ""
echo "To run on connected device:"
echo "  flutter run"
echo ""
echo "To start backend:"
echo "  cd $SERVER_DIR"
echo "  dart pub get"
echo "  dart bin/main.dart"
echo ""
