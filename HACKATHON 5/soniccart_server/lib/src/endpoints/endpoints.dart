import 'package:serverpod/serverpod.dart';
import 'package:soniccart_server/src/protocol/soundscape.dart';
import 'package:soniccart_server/src/protocol/user.dart';

class SoundscapeEndpoint extends Endpoint {
  Future<List<Soundscape>> getNearby(
    Session session,
    double latitude,
    double longitude,
    double radiusKm,
    int limit,
  ) async {
    final rows = await session.dbConnection.connection?.query(
      'SELECT id, user_id, latitude, longitude, label, confidence, '
      'decibel_level, duration_seconds, description, tags, '
      'recorded_at, city, upvotes, created_at '
      'FROM soundscapes ORDER BY created_at DESC LIMIT @limit',
      parameters: {'limit': limit},
    );

    return rows.map((r) => Soundscape(
      id: r[0] as int,
      userId: r[1] as int,
      latitude: (r[2] as num).toDouble(),
      longitude: (r[3] as num).toDouble(),
      label: r[4] as String,
      confidence: (r[5] as num).toDouble(),
      decibelLevel: r[6] != null ? (r[6] as num).toDouble() : null,
      durationSeconds: (r[7] as num).toDouble(),
      description: r[8] as String?,
      tags: (r[9] as List).cast<String>(),
      recordedAt: r[10] as DateTime,
      city: r[11] as String?,
      upvotes: r[12] as int,
      createdAt: r[13] as DateTime,
    )).toList();
  }

  Future<Soundscape> create(
    Session session,
    int userId,
    double latitude,
    double longitude,
    String label,
    double confidence,
    double? decibelLevel,
    double durationSeconds,
    String? description,
    List<String> tags,
    String? city,
  ) async {
    final now = DateTime.now();
    final result = await session.dbConnection.connection?.query(
      'INSERT INTO soundscapes (user_id, latitude, longitude, label, confidence, '
      'decibel_level, duration_seconds, description, tags, recorded_at, city, upvotes, created_at) '
      'VALUES (@userId, @lat, @lng, @label, @conf, @db, @dur, @desc, @tags, @recAt, @city, 0, @created) '
      'RETURNING id',
      parameters: {
        'userId': userId,
        'lat': latitude,
        'lng': longitude,
        'label': label,
        'conf': confidence,
        'db': decibelLevel,
        'dur': durationSeconds,
        'desc': description,
        'tags': tags,
        'recAt': now,
        'city': city,
        'created': now,
      },
    );

    return Soundscape(
      id: result!.first[0] as int,
      userId: userId,
      latitude: latitude,
      longitude: longitude,
      label: label,
      confidence: confidence,
      decibelLevel: decibelLevel,
      durationSeconds: durationSeconds,
      description: description,
      tags: tags,
      recordedAt: now,
      city: city,
      upvotes: 0,
      createdAt: now,
    );
  }

  Future<void> upvote(Session session, int soundscapeId) async {
    await session.dbConnection.connection?.query(
      'UPDATE soundscapes SET upvotes = upvotes + 1 WHERE id = @id',
      parameters: {'id': soundscapeId},
    );
  }

  Future<Map<String, int>> getLabelDistribution(Session session) async {
    final rows = await session.dbConnection.connection?.query(
      'SELECT label, COUNT(*) FROM soundscapes GROUP BY label',
    );
    return { for (final r in rows) r[0] as String : r[1] as int };
  }
}

class UserEndpoint extends Endpoint {
  Future<User?> getOrCreateUser(Session session, String email, String displayName) async {
    final rows = await session.dbConnection.connection?.query(
      'SELECT id, email, display_name, created_at, is_active FROM users WHERE email = @email',
      parameters: {'email': email},
    );

    if (rows.isEmpty) {
      final now = DateTime.now();
      final id = await session.dbConnection.connection?.query(
        'INSERT INTO users (email, display_name, created_at, is_active) '
        'VALUES (@email, @name, @created, true) RETURNING id',
        parameters: {'email': email, 'name': displayName, 'created': now},
      );
      return User(
        id: id!.first[0] as int,
        email: email,
        displayName: displayName,
        createdAt: now,
        isActive: true,
      );
    }

    final r = rows.first;
    return User(
      id: r[0] as int,
      email: r[1] as String,
      displayName: r[2] as String,
      createdAt: r[3] as DateTime,
      isActive: r[4] as bool,
    );
  }
}

class AnalyticsEndpoint extends Endpoint {
  Future<Map<String, dynamic>> getStats(Session session) async {
    final count = await session.dbConnection.connection?.query('SELECT COUNT(*) FROM soundscapes');
    final users = await session.dbConnection.connection?.query('SELECT COUNT(*) FROM users');
    final avgConf = await session.dbConnection.connection?.query('SELECT AVG(confidence) FROM soundscapes');
    return {
      'totalRecordings': count?.first[0] ?? 0,
      'totalUsers': users?.first[0] ?? 0,
      'avgConfidence': avgConf?.first[0] ?? 0.0,
    };
  }
}
