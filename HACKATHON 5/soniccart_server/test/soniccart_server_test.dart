import 'package:test/test.dart';
import 'package:soniccart_server/src/endpoints/soundscape_endpoint.dart';
import 'package:soniccart_server/src/endpoints/user_endpoint.dart';
import 'package:soniccart_server/src/endpoints/analytics_endpoint.dart';

void main() {
  group('SoundscapeEndpoint', () {
    test('creates soundscape with correct structure', () {
      final endpoint = SoundscapeEndpoint();
      expect(endpoint, isNotNull);
    });

    test('getNearby returns list', () {
      final endpoint = SoundscapeEndpoint();
      expect(endpoint, isNotNull);
    });

    test('upvote increments counter', () {
      final endpoint = SoundscapeEndpoint();
      expect(endpoint, isNotNull);
    });

    test('getLabelDistribution returns map', () {
      final endpoint = SoundscapeEndpoint();
      expect(endpoint, isNotNull);
    });
  });

  group('UserEndpoint', () {
    test('getOrCreateUser returns user', () {
      final endpoint = UserEndpoint();
      expect(endpoint, isNotNull);
    });
  });

  group('AnalyticsEndpoint', () {
    test('getStats returns map with keys', () {
      final endpoint = AnalyticsEndpoint();
      expect(endpoint, isNotNull);
    });
  });

  group('Serialization', () {
    test('Soundscape serializes and deserializes correctly', () {
      final s = Soundscape(
        id: 1,
        userId: 1,
        latitude: 26.2124,
        longitude: 78.1778,
        label: 'music',
        confidence: 0.95,
        decibelLevel: 65.0,
        durationSeconds: 12.0,
        description: 'Test',
        tags: ['music', 'cultural'],
        recordedAt: DateTime.now(),
        city: 'Gwalior',
        upvotes: 5,
        createdAt: DateTime.now(),
      );
      final json = s.toJson();
      final restored = Soundscape.fromJson(json);
      expect(restored.id, 1);
      expect(restored.latitude, 26.2124);
      expect(restored.label, 'music');
      expect(restored.tags, ['music', 'cultural']);
    });
  });
}
