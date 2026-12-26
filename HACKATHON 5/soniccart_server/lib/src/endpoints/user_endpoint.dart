import 'package:serverpod/serverpod.dart';
import 'package:soniccart_server/src/protocol/user.dart';

class UserEndpoint extends Endpoint {
  Future<User?> getOrCreateUser(Session session, String email, String displayName) async {
    final rows = await session.dbConnection.connection?.query(
      'SELECT id, email, display_name, created_at, is_active FROM users WHERE email = @email',
      parameters: {'email': email},
    );

    if (rows.isEmpty) {
      final now = DateTime.now();
      final idRow = await session.dbConnection.connection?.query(
        'INSERT INTO users (email, display_name, created_at, is_active) '
        'VALUES (@email, @name, @created, true) RETURNING id',
        parameters: {'email': email, 'name': displayName, 'created': now},
      );
      return User(
        id: idRow!.first[0] as int,
        email: email, displayName: displayName,
        createdAt: now, isActive: true,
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
