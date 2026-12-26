#!/bin/bash
# SonicCart Complete Verification Script
# Tests server and app readiness

echo "========================================="
echo "SonicCart Final Verification"
echo "========================================="
echo ""

# Test 1: Server health
echo "[1/6] Testing server health..."
RESPONSE=$(curl -s http://localhost:8080/health)
if echo "$RESPONSE" | grep -q "ok"; then
    echo "  ✓ Server is running"
else
    echo "  ✗ Server is not running"
    exit 1
fi

# Test 2: Get soundscapes
echo "[2/6] Testing get soundscapes..."
RESPONSE=$(curl -s "http://localhost:8080/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50")
if echo "$RESPONSE" | grep -q "street_noise"; then
    echo "  ✓ Get soundscapes working"
else
    echo "  ✗ Get soundscapes failed"
    exit 1
fi

# Test 3: Create soundscape
echo "[3/6] Testing create soundscape..."
RESPONSE=$(curl -s -X POST "http://localhost:8080/api/soundscapes/create" \
    -H "Content-Type: application/json" \
    -d '{"userId":1,"latitude":26.2124,"longitude":78.1778,"label":"music","confidence":0.95,"decibelLevel":65.0,"durationSeconds":12.0,"tags":["music","cultural"]}')
if echo "$RESPONSE" | grep -q "id"; then
    echo "  ✓ Create soundscape working"
else
    echo "  ✗ Create soundscape failed"
    exit 1
fi

# Test 4: Upvote
echo "[4/6] Testing upvote..."
RESPONSE=$(curl -s -X POST "http://localhost:8080/api/soundscapes/1/upvote")
if echo "$RESPONSE" | grep -q "success"; then
    echo "  ✓ Upvote working"
else
    echo "  ✗ Upvote failed"
    exit 1
fi

# Test 5: Analytics
echo "[5/6] Testing analytics..."
RESPONSE=$(curl -s "http://localhost:8080/api/analytics/labels")
if echo "$RESPONSE" | grep -q "street_noise"; then
    echo "  ✓ Analytics working"
else
    echo "  ✗ Analytics failed"
    exit 1
fi

# Test 6: Check APK
echo "[6/6] Checking APK build..."
if [ -f "/d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 5/soniccart_flutter/build/app/outputs/flutter-apk/app-release.apk" ]; then
    SIZE=$(ls -lh "/d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 5/soniccart_flutter/build/app/outputs/flutter-apk/app-release.apk" | awk '{print $5}')
    echo "  ✓ APK built successfully ($SIZE)"
else
    echo "  ⏳ APK build still in progress..."
fi

echo ""
echo "========================================="
echo "Verification Complete"
echo "========================================="
