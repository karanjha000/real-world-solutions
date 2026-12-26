import 'package:serverpod/serverpod.dart';

part 'auth_endpoint.g.dart';

class AuthEndpoint extends Endpoint {
  AuthEndpoint(super.serverpod);

  Future<Map<String, dynamic>> register(Session session, Map<String, dynamic> params) async {
    try {
      final email = params['email'] as String;
      final password = params['password'] as String;
      final name = params['name'] as String;
      final age = params['age'] as int?;

      final passwordHash = _hashPassword(password);

      final result = await session.conn.execute(
        '''
        INSERT INTO users (email, password_hash, name, age, created_at, updated_at)
        VALUES (\$1, \$2, \$3, \$4, NOW(), NOW())
        RETURNING id
        ''',
        parameters: [email, passwordHash, name, age],
      );

      final userId = result[0][0] as int;

      await session.conn.execute(
        '''
        INSERT INTO user_profiles (user_id, preferred_language, timezone, created_at, updated_at)
        VALUES (\$1, \$2, \$3, NOW(), NOW())
        ''',
        parameters: [userId, 'en', 'Asia/Kolkata'],
      );

      return {'id': userId, 'email': email, 'name': name, 'age': age};
    } catch (e) {
      if (e.toString().contains('unique')) {
        throw ApiException('Email already registered', 409);
      }
      throw ApiException('Registration failed: $e', 500);
    }
  }

  Future<Map<String, dynamic>> login(Session session, Map<String, dynamic> params) async {
    try {
      final email = params['email'] as String;
      final password = params['password'] as String;

      final result = await session.conn.execute(
        'SELECT id, password_hash FROM users WHERE email = \$1',
        parameters: [email],
      );

      if (result.isEmpty) {
        throw ApiException('Invalid email or password', 401);
      }

      final userId = result[0][0] as int;
      final storedHash = result[0][1] as String;

      if (!_verifyPassword(password, storedHash)) {
        throw ApiException('Invalid email or password', 401);
      }

      final token = _generateToken();
      final expiresAt = DateTime.now().add(const Duration(days: 30));

      await session.conn.execute(
        'INSERT INTO auth_tokens (token, user_id, expires_at, created_at) VALUES (\$1, \$2, \$3, NOW())',
        parameters: [token, userId, expiresAt.toIso8601String()],
      );

      return {'token': token, 'userId': userId, 'expiresAt': expiresAt.toIso8601String()};
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Login failed', 500);
    }
  }

  Future<Map<String, dynamic>> getProfile(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final result = await session.conn.execute(
      'SELECT u.id, u.email, u.name, u.age, u.created_at FROM users u WHERE u.id = \$1',
      parameters: [userId],
    );

    if (result.isEmpty) {
      throw ApiException('User not found', 404);
    }

    return {
      'id': result[0][0] as int,
      'email': result[0][1] as String,
      'name': result[0][2] as String,
      'age': result[0][3] as int?,
      'createdAt': (result[0][4] as DateTime).toIso8601String(),
    };
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return '$hash';
  }

  bool _verifyPassword(String password, String storedHash) {
    final hash = _hashPassword(password);
    return hash == storedHash;
  }

  String _generateToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }
}
