#!/bin/bash
# SonicCart Server Test Script
# Tests all API endpoints

BASE_URL="http://localhost:8080"
PASSED=0
FAILED=0

echo "========================================="
echo "SonicCart API Test Suite"
echo "========================================="
echo ""

# Test 1: Health check
echo "[1/5] Testing health endpoint..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/health")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ Health check passed"
    PASSED=$((PASSED + 1))
else
    echo "  ✗ Health check failed (HTTP $RESPONSE)"
    FAILED=$((FAILED + 1))
fi

# Test 2: Get soundscapes
echo "[2/5] Testing get soundscapes..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ Get soundscapes passed"
    PASSED=$((PASSED + 1))
else
    echo "  ✗ Get soundscapes failed (HTTP $RESPONSE)"
    FAILED=$((FAILED + 1))
fi

# Test 3: Create soundscape
echo "[3/5] Testing create soundscape..."
RESPONSE=$(curl -s -X POST "$BASE_URL/api/soundscapes/create" \
    -H "Content-Type: application/json" \
    -d '{"userId":1,"latitude":26.2124,"longitude":78.1778,"label":"test","confidence":0.9,"decibelLevel":60.0,"durationSeconds":10.0,"tags":["test"]}' \
    -o /dev/null -w "%{http_code}")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ Create soundscape passed"
    PASSED=$((PASSED + 1))
else
    echo "  ✗ Create soundscape failed (HTTP $RESPONSE)"
    FAILED=$((FAILED + 1))
fi

# Test 4: Upvote soundscape
echo "[4/5] Testing upvote soundscape..."
RESPONSE=$(curl -s -X POST "$BASE_URL/api/soundscapes/1/upvote" -o /dev/null -w "%{http_code}")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ Upvote soundscape passed"
    PASSED=$((PASSED + 1))
else
    echo "  ✗ Upvote soundscape failed (HTTP $RESPONSE)"
    FAILED=$((FAILED + 1))
fi

# Test 5: Get analytics
echo "[5/5] Testing analytics endpoint..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/api/analytics/labels")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ Analytics endpoint passed"
    PASSED=$((PASSED + 1))
else
    echo "  ✗ Analytics endpoint failed (HTTP $RESPONSE)"
    FAILED=$((FAILED + 1))
fi

echo ""
echo "========================================="
echo "Test Results: $PASSED passed, $FAILED failed"
echo "========================================="

if [ $FAILED -eq 0 ]; then
    echo "All tests passed!"
    exit 0
else
    echo "Some tests failed!"
    exit 1
fi
