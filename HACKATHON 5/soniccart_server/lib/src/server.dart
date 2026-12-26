import 'dart:io';
import 'dart:convert';

import 'protocol/soundscape.dart';
import 'protocol/user.dart';

Future<void> runServer(List<String> args) async {
  var port = 8080;
  var host = '0.0.0.0';

  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--port' && i + 1 < args.length) {
      port = int.tryParse(args[i + 1]) ?? 8080;
    }
    if (args[i] == '--host' && i + 1 < args.length) {
      host = args[i + 1];
    }
  }

  print('Starting SonicCart Server on $host:$port...');

  final server = await HttpServer.bind(host, port);
  print('Server running at http://$host:$port');
  print('Health check: http://$host:$port/health');

  await for (final request in server) {
    await _handleRequest(request);
  }
}

Future<void> _handleRequest(HttpRequest request) async {
  final path = request.uri.path;
  final method = request.method;

  request.response.headers.set('Access-Control-Allow-Origin', '*');
  request.response.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  request.response.headers.set('Access-Control-Allow-Headers', 'Content-Type');
  request.response.headers.contentType = ContentType.json;

  if (method == 'OPTIONS') {
    request.response.statusCode = 204;
    await request.response.close();
    return;
  }

  try {
    if (path == '/health') {
      request.response
        ..statusCode = 200
        ..write(jsonEncode({'status': 'ok', 'service': 'soniccart', 'timestamp': DateTime.now().toIso8601String()}));
      await request.response.close();
      return;
    }

    if (path.startsWith('/api/soundscapes')) {
      await _handleSoundscapes(request, path, method);
    } else if (path.startsWith('/api/users')) {
      await _handleUsers(request, path, method);
    } else if (path.startsWith('/api/analytics')) {
      await _handleAnalytics(request, path, method);
    } else {
      request.response
        ..statusCode = 404
        ..write(jsonEncode({'error': 'Not found', 'path': path}));
      await request.response.close();
    }
  } catch (e) {
    print('Error: $e');
    request.response
      ..statusCode = 500
      ..write(jsonEncode({'error': 'Internal server error'}));
    await request.response.close();
  }
}

Future<void> _handleSoundscapes(HttpRequest request, String path, String method) async {
  if (method == 'GET' && path.contains('/nearby')) {
    final limit = int.tryParse(request.uri.queryParameters['limit'] ?? '50') ?? 50;
    final data = _getSeedData();
    request.response
      ..statusCode = 200
      ..write(jsonEncode(data.take(limit).map((s) => s.toJson()).toList()));
    await request.response.close();
  } else if (method == 'POST' && path == '/api/soundscapes/create') {
    final body = await utf8.decoder.bind(request).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final s = Soundscape(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      userId: json['userId'] as int? ?? 1,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      label: json['label'] as String? ?? 'unknown',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      decibelLevel: json['decibelLevel'] != null ? (json['decibelLevel'] as num).toDouble() : null,
      durationSeconds: (json['durationSeconds'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String?,
      tags: (json['tags'] as List?)?.cast<String>() ?? [],
      recordedAt: DateTime.now(),
      city: json['city'] as String?,
      upvotes: 0,
      createdAt: DateTime.now(),
    );
    request.response
      ..statusCode = 200
      ..write(jsonEncode(s.toJson()));
    await request.response.close();
  } else if (method == 'POST' && path.contains('/upvote')) {
    request.response
      ..statusCode = 200
      ..write(jsonEncode({'success': true}));
    await request.response.close();
  } else {
    request.response.statusCode = 404;
    await request.response.close();
  }
}

Future<void> _handleUsers(HttpRequest request, String path, String method) async {
  if (method == 'POST' && path == '/api/users/getOrCreate') {
    final body = await utf8.decoder.bind(request).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final user = User(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      email: json['email'] as String? ?? 'user@soniccart.app',
      displayName: json['displayName'] as String? ?? 'Anonymous',
      createdAt: DateTime.now(),
      isActive: true,
    );
    request.response
      ..statusCode = 200
      ..write(jsonEncode(user.toJson()));
    await request.response.close();
  } else {
    request.response.statusCode = 404;
    await request.response.close();
  }
}

Future<void> _handleAnalytics(HttpRequest request, String path, String method) async {
  if (method == 'GET' && path == '/api/analytics/labels') {
    final data = _getSeedData();
    final dist = <String, int>{};
    for (final s in data) {
      dist[s.label] = (dist[s.label] ?? 0) + 1;
    }
    request.response
      ..statusCode = 200
      ..write(jsonEncode(dist));
    await request.response.close();
  } else {
    request.response.statusCode = 404;
    await request.response.close();
  }
}

List<Soundscape> _getSeedData() => [
  Soundscape(id: 1, userId: 1, latitude: 26.2183, longitude: 78.1828, label: 'street_noise', confidence: 0.92, decibelLevel: 72.5, durationSeconds: 5.0, description: 'Busy intersection near Dashmesh Nagar', tags: ['traffic','loud'], recordedAt: DateTime.now().subtract(const Duration(days: 1)), city: 'Gwalior', upvotes: 12, createdAt: DateTime.now().subtract(const Duration(days: 1))),
  Soundscape(id: 2, userId: 1, latitude: 26.1969, longitude: 78.1684, label: 'quiet_ambient', confidence: 0.89, decibelLevel: 38.2, durationSeconds: 8.0, description: 'Peaceful evening at Jai Vilas Palace garden', tags: ['peaceful','nature'], recordedAt: DateTime.now().subtract(const Duration(days: 2)), city: 'Gwalior', upvotes: 24, createdAt: DateTime.now().subtract(const Duration(days: 2))),
  Soundscape(id: 3, userId: 1, latitude: 26.2146, longitude: 78.1778, label: 'music', confidence: 0.95, decibelLevel: 65.0, durationSeconds: 12.0, description: 'Live qawwali at local cafe near Roop Singh Nagar', tags: ['music','cultural'], recordedAt: DateTime.now().subtract(const Duration(days: 3)), city: 'Gwalior', upvotes: 18, createdAt: DateTime.now().subtract(const Duration(days: 3))),
  Soundscape(id: 4, userId: 1, latitude: 26.2012, longitude: 78.1743, label: 'nature_birds', confidence: 0.94, decibelLevel: 45.8, durationSeconds: 15.0, description: 'Morning birdsong at Tigra Dam area', tags: ['nature','birds','peaceful'], recordedAt: DateTime.now().subtract(const Duration(days: 4)), city: 'Gwalior', upvotes: 31, createdAt: DateTime.now().subtract(const Duration(days: 4))),
  Soundscape(id: 5, userId: 1, latitude: 26.2195, longitude: 78.1801, label: 'market_chaos', confidence: 0.87, decibelLevel: 81.3, durationSeconds: 6.0, description: 'Busy market area near Gandhi Market', tags: ['traffic','market','crowd'], recordedAt: DateTime.now().subtract(const Duration(days: 5)), city: 'Gwalior', upvotes: 8, createdAt: DateTime.now().subtract(const Duration(days: 5))),
  Soundscape(id: 6, userId: 1, latitude: 26.2081, longitude: 78.1705, label: 'religious_chants', confidence: 0.91, decibelLevel: 58.0, durationSeconds: 20.0, description: 'Evening aarti at Sas-Bahu Temple', tags: ['religious','cultural','peaceful'], recordedAt: DateTime.now().subtract(const Duration(days: 6)), city: 'Gwalior', upvotes: 27, createdAt: DateTime.now().subtract(const Duration(days: 6))),
  Soundscape(id: 7, userId: 1, latitude: 26.2056, longitude: 78.1862, label: 'construction_noise', confidence: 0.85, decibelLevel: 88.0, durationSeconds: 10.0, description: 'Construction activity near Thatipur', tags: ['construction','loud'], recordedAt: DateTime.now().subtract(const Duration(days: 7)), city: 'Gwalior', upvotes: 3, createdAt: DateTime.now().subtract(const Duration(days: 7))),
  Soundscape(id: 8, userId: 1, latitude: 26.2178, longitude: 78.1654, label: 'water_flow', confidence: 0.93, decibelLevel: 52.0, durationSeconds: 18.0, description: 'Stream near Gwalior Fort base', tags: ['nature','water','peaceful'], recordedAt: DateTime.now().subtract(const Duration(days: 8)), city: 'Gwalior', upvotes: 19, createdAt: DateTime.now().subtract(const Duration(days: 8))),
];
