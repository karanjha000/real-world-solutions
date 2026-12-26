import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:mindlog_app/core/database.dart';
import 'package:mindlog_app/features/auth/auth_providers.dart';

const _uuid = Uuid();

// ──────────────────────────────────────────────────────────
// JournalRepository — in-memory + SharedPreferences store
// ──────────────────────────────────────────────────────────

class JournalRepository {
  JournalRepository(this._db, this._auth);

  final LocalStorage _db;
  final AuthState _auth;

  final List<Map<String, dynamic>> _cache = [];

  List<Map<String, dynamic>> getAllEntries() {
    _cache.sort((a, b) => DateTime.parse(b['createdAt']).compareTo(DateTime.parse(a['createdAt'])));
    return List.unmodifiable(_cache);
  }

  Future<void> loadEntries() async {
    final rows = await _db.getJournalEntries();
    _cache
      ..clear()
      ..addAll(rows);
  }

  Future<void> addEntry(String content, String? mood, List<String> tags) async {
    final entry = {
      'id': _uuid.v4(),
      'userId': _auth.userId ?? 'local',
      'content': content,
      'createdAt': DateTime.now().toIso8601String(),
      'tags': tags.join(','),
      'mood': mood ?? 'neutral',
      'synced': false,
    };
    await _db.addJournalEntry(entry);
    _cache.insert(0, entry);
  }

  Future<void> removeEntry(String id) async {
    await _db.deleteJournalEntry(id);
    _cache.removeWhere((e) => e['id'] == id);
  }
}

// ──────────────────────────────────────────────────────────
// MoodRepository
// ──────────────────────────────────────────────────────────

class MoodRepository {
  MoodRepository(this._db, this._auth);

  final LocalStorage _db;
  final AuthState _auth;

  final List<Map<String, dynamic>> _cache = [];

  List<Map<String, dynamic>> getAllMoods() {
    _cache.sort((a, b) => DateTime.parse(b['loggedAt']).compareTo(DateTime.parse(a['loggedAt'])));
    return List.unmodifiable(_cache);
  }

  Future<void> loadMoods() async {
    final rows = await _db.getMoodLogs();
    _cache
      ..clear()
      ..addAll(rows);
  }

  Future<void> addMood(String mood, int intensity, String? note) async {
    final entry = {
      'id': _uuid.v4(),
      'userId': _auth.userId ?? 'local',
      'mood': mood,
      'intensity': intensity,
      'note': note,
      'loggedAt': DateTime.now().toIso8601String(),
      'synced': false,
    };
    await _db.addMoodLog(entry);
    _cache.insert(0, entry);
  }
}

// ──────────────────────────────────────────────────────────
// Providers
// ──────────────────────────────────────────────────────────

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final auth = ref.watch(authProvider);
  return JournalRepository(db, auth);
});

final moodRepositoryProvider = Provider<MoodRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final auth = ref.watch(authProvider);
  return MoodRepository(db, auth);
});
