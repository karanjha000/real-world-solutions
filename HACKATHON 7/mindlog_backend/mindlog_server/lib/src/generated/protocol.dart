// Generated protocol definitions for MindLog
// Run `dart run serverpod generate` to regenerate

import 'package:serverpod/serverpod.dart';

// JournalEntry — a single journal entry
class JournalEntry {
  final String id;
  final String userId;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final String? mood;
  final bool synced;

  JournalEntry({
    required this.id,
    required this.userId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.mood,
    this.synced = false,
  });

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'content': content,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'tags': tags,
    'mood': mood,
    'synced': synced,
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    userId: json['userId'] as String,
    content: json['content'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    tags: (json['tags'] as List?)?.cast<String>() ?? [],
    mood: json['mood'] as String?,
    synced: json['synced'] as bool? ?? false,
  );
}

// MoodLog — a mood check-in
class MoodLog {
  final String id;
  final String userId;
  final String mood;
  final int intensity;
  final String? note;
  final DateTime loggedAt;
  final bool synced;

  MoodLog({
    required this.id,
    required this.userId,
    required this.mood,
    required this.intensity,
    this.note,
    required this.loggedAt,
    this.synced = false,
  });

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'mood': mood,
    'intensity': intensity,
    'note': note,
    'loggedAt': loggedAt.toIso8601String(),
    'synced': synced,
  };

  factory MoodLog.fromJson(Map<String, dynamic> json) => MoodLog(
    id: json['id'] as String,
    userId: json['userId'] as String,
    mood: json['mood'] as String,
    intensity: json['intensity'] as int,
    note: json['note'] as String?,
    loggedAt: DateTime.parse(json['loggedAt'] as String),
    synced: json['synced'] as bool? ?? false,
  );
}

// Analytics result
class SentimentTrend {
  final String period;
  final double averageMood;
  final String dominantMood;
  final List<double> dailyScores;

  SentimentTrend({
    required this.period,
    required this.averageMood,
    required this.dominantMood,
    required this.dailyScores,
  });

  @override
  Map<String, dynamic> toJson() => {
    'period': period,
    'averageMood': averageMood,
    'dominantMood': dominantMood,
    'dailyScores': dailyScores,
  };

  factory SentimentTrend.fromJson(Map<String, dynamic> json) => SentimentTrend(
    period: json['period'] as String,
    averageMood: (json['averageMood'] as num).toDouble(),
    dominantMood: json['dominantMood'] as String,
    dailyScores: (json['dailyScores'] as List).map((e) => (e as num).toDouble()).toList(),
  );
}

// Sync result for offline-first sync
class SyncResult {
  final List<JournalEntry> entries;
  final List<MoodLog> moods;
  final DateTime lastSync;

  SyncResult({
    required this.entries,
    required this.moods,
    required this.lastSync,
  });

  @override
  Map<String, dynamic> toJson() => {
    'entries': entries.map((e) => e.toJson()).toList(),
    'moods': moods.map((e) => e.toJson()).toList(),
    'lastSync': lastSync.toIso8601String(),
  };

  factory SyncResult.fromJson(Map<String, dynamic> json) => SyncResult(
    entries: (json['entries'] as List).map((e) => JournalEntry.fromJson(e)).toList(),
    moods: (json['moods'] as List).map((e) => MoodLog.fromJson(e)).toList(),
    lastSync: DateTime.parse(json['lastSync'] as String),
  );
}
