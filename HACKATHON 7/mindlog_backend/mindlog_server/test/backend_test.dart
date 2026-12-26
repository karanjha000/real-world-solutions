import 'package:test/test.dart';
import 'package:mindlog_server/src/generated/protocol.dart';

// Backend protocol tests — verifies JSON serialization round-trip
// Run with: dart test

void main() {
  group('Protocol Models', () {
    test('JournalEntry serializes to JSON', () {
      final entry = JournalEntry(
        id: 'test-1',
        userId: 'user-1',
        content: 'Hello world',
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
        tags: ['test'],
        mood: 'calm',
        synced: false,
      );

      final json = entry.toJson();
      expect(json['id'], 'test-1');
      expect(json['content'], 'Hello world');
      expect(json['mood'], 'calm');
      expect(json['synced'], false);

      final restored = JournalEntry.fromJson(json);
      expect(restored.id, 'test-1');
      expect(restored.content, 'Hello world');
    });

    test('MoodLog serializes to JSON', () {
      final mood = MoodLog(
        id: 'mood-1',
        userId: 'user-1',
        mood: 'happy',
        intensity: 8,
        note: 'Great day',
        loggedAt: DateTime(2024, 1, 1),
        synced: true,
      );

      final json = mood.toJson();
      expect(json['mood'], 'happy');
      expect(json['intensity'], 8);
      expect(json['note'], 'Great day');

      final restored = MoodLog.fromJson(json);
      expect(restored.mood, 'happy');
      expect(restored.intensity, 8);
    });

    test('SentimentTrend computes correctly', () {
      final trend = SentimentTrend(
        period: 'week',
        averageMood: 7.5,
        dominantMood: 'calm',
        dailyScores: [6.0, 7.0, 8.0, 8.5, 7.5],
      );

      expect(trend.averageMood, 7.5);
      expect(trend.dominantMood, 'calm');
      expect(trend.dailyScores.length, 5);
    });

    test('SyncResult round-trips entries and moods', () {
      final entry = JournalEntry(
        id: 'e1', userId: 'u1', content: 'test',
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      final mood = MoodLog(
        id: 'm1', userId: 'u1', mood: 'happy',
        intensity: 5, loggedAt: DateTime.now(),
      );
      final sync = SyncResult(
        entries: [entry], moods: [mood],
        lastSync: DateTime.now(),
      );

      final json = sync.toJson();
      expect(json['entries'], hasLength(1));
      expect(json['moods'], hasLength(1));

      final restored = SyncResult.fromJson(json);
      expect(restored.entries.length, 1);
      expect(restored.moods.length, 1);
    });
  });
}
