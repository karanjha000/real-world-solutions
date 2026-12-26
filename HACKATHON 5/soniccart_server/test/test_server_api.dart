# SonicCart Server Test Suite
# Run with: dart test/test_server_api.dart

import 'dart:io';
import 'dart:convert';

void main() async {
  print('Starting SonicCart Server API Tests...\n');

  // Start the server in background
  print('Starting server...');
  final serverProcess = await Process.start(
    'dart',
    ['bin/main.dart'],
    mode: ProcessStartMode.detachedWithStdio,
  );

  await Future.delayed(const Duration(seconds: 3));

  final baseUrl = 'http://localhost:8080';
  int passed = 0;
  int failed = 0;

  // Test 1: Health check
  print('[1/5] Testing health endpoint...');
  try {
    final response = await HttpClient().getUrl(Uri.parse('$baseUrl/health'));
    final result = await response.close();
    if (result.statusCode == 200) {
      print('  ✓ Health check passed');
      passed++;
    } else {
      print('  ✗ Health check failed (HTTP ${result.statusCode})');
      failed++;
    }
  } catch (e) {
    print('  ✗ Health check failed: $e');
    failed++;
  }

  // Test 2: Get soundscapes
  print('[2/5] Testing get soundscapes...');
  try {
    final response = await HttpClient().getUrl(Uri.parse('$baseUrl/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50'));
    final result = await response.close();
    if (result.statusCode == 200) {
      print('  ✓ Get soundscapes passed');
      passed++;
    } else {
      print('  ✗ Get soundscapes failed (HTTP ${result.statusCode})');
      failed++;
    }
  } catch (e) {
    print('  ✗ Get soundscapes failed: $e');
    failed++;
  }

  // Test 3: Create soundscape
  print('[3/5] Testing create soundscape...');
  try {
    final request = await HttpClient().postUrl(Uri.parse('$baseUrl/api/soundscapes/create'));
    request.headers.set('Content-Type', 'application/json');
    request.add(utf8.encode('{"userId":1,"latitude":26.2124,"longitude":78.1778,"label":"test","confidence":0.9,"decibelLevel":60.0,"durationSeconds":10.0,"tags":["test"]}'));
    final result = await request.close();
    if (result.statusCode == 200) {
      print('  ✓ Create soundscape passed');
      passed++;
    } else {
      print('  ✗ Create soundscape failed (HTTP ${result.statusCode})');
      failed++;
    }
  } catch (e) {
    print('  ✗ Create soundscape failed: $e');
    failed++;
  }

  // Test 4: Upvote soundscape
  print('[4/5] Testing upvote soundscape...');
  try {
    final request = await HttpClient().postUrl(Uri.parse('$baseUrl/api/soundscapes/1/upvote'));
    final result = await request.close();
    if (result.statusCode == 200) {
      print('  ✓ Upvote soundscape passed');
      passed++;
    } else {
      print('  ✗ Upvote soundscape failed (HTTP ${result.statusCode})');
      failed++;
    }
  } catch (e) {
    print('  ✗ Upvote soundscape failed: $e');
    failed++;
  }

  // Test 5: Get analytics
  print('[5/5] Testing analytics endpoint...');
  try {
    final response = await HttpClient().getUrl(Uri.parse('$baseUrl/api/analytics/labels'));
    final result = await response.close();
    if (result.statusCode == 200) {
      print('  ✓ Analytics endpoint passed');
      passed++;
    } else {
      print('  ✗ Analytics endpoint failed (HTTP ${result.statusCode})');
      failed++;
    }
  } catch (e) {
    print('  ✗ Analytics endpoint failed: $e');
    failed++;
  }

  print('\n=========================================');
  print('Test Results: $passed passed, $failed failed');
  print('=========================================');

  if (failed == 0) {
    print('All tests passed!');
    exit(0);
  } else {
    print('Some tests failed!');
    exit(1);
  }
}
