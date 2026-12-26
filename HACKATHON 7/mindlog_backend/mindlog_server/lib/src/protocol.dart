import 'package:serverpod/serverpod.dart';

// Journal entry protocol
class JournalEntry {
  String id;
  String userId;
  String content;
  DateTime createdAt;
  DateTime updatedAt;
  List<String> tags;
  String? mood; // 'happy', 'sad', 'anxious', 'calm', 'excited', 'neutral'
  bool synced;
}

// Mood log protocol
class MoodLog {
  String id;
  String userId;
  String mood; // 'happy', 'sad', 'anxious', 'calm', 'excited', 'neutral'
  int intensity; // 1-10
  String? note;
  DateTime loggedAt;
  bool synced;
}

// User profile protocol
class UserProfile {
  String id;
  String email;
  String name;
  DateTime createdAt;
  DateTime? lastActive;
}

// Analytics result
class SentimentTrend {
  String period; // 'day', 'week', 'month'
  double averageMood;
  String dominantMood;
  List<double> dailyScores;
}

class MoodCalendar {
  Map<String, String> moodByDate; // '2026-12-20': 'calm'
  List<String> insights;
}

class SyncResult {
  List<JournalEntry> entries;
  List<MoodLog> moods;
  DateTime lastSync;
}
