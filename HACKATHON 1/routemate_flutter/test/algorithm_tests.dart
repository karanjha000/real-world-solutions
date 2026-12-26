import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Haversine formula helpers
  double toRad(double deg) => deg * pi / 180.0;

  // Haversine formula: distance between two lat/lng points in km
  double haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadius = 6371.0;
    final dLat = toRad(lat2 - lat1);
    final dLng = toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(toRad(lat1)) * cos(toRad(lat2)) *
            sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  // Time overlap percentage
  double timeOverlapPercent(int h1, int m1, int h2, int m2) {
    final mins1 = h1 * 60 + m1;
    final mins2 = h2 * 60 + m2;
    final diff = (mins1 - mins2).abs();
    const threshold = 30;
    if (diff <= threshold) return 1.0;
    if (diff <= 120) return 1.0 - (diff - threshold) / 90.0;
    return 0.0;
  }

  // Haversine tests
  test('Same point returns 0 distance', () {
    final dist = haversineKm(26.2183, 78.1828, 26.2183, 78.1828);
    expect(dist, closeTo(0.0, 0.01));
  });

  test('Gwalior nearby points ~0.7km apart', () {
    final dist = haversineKm(26.2183, 78.1828, 26.2234, 78.1876);
    expect(dist, closeTo(0.7, 0.5));
  });

  test('Gwalior to Delhi ~500km', () {
    final dist = haversineKm(26.2183, 78.1828, 28.6139, 77.2090);
    expect(dist, closeTo(500, 50));
  });

  // Time overlap tests
  test('Identical times = 100% overlap', () {
    expect(timeOverlapPercent(8, 30, 8, 30), closeTo(1.0, 0.01));
  });

  test('15 min difference = 100% overlap', () {
    expect(timeOverlapPercent(8, 30, 8, 15), closeTo(1.0, 0.01));
  });

  test('30 min difference = 100% overlap', () {
    expect(timeOverlapPercent(8, 30, 8, 0), closeTo(1.0, 0.01));
  });

  test('60 min difference = 67% overlap', () {
    expect(timeOverlapPercent(8, 30, 9, 30), closeTo(0.67, 0.05));
  });

  test('2 hour difference = 0% overlap', () {
    expect(timeOverlapPercent(8, 30, 10, 30), closeTo(0.0, 0.01));
  });
}
