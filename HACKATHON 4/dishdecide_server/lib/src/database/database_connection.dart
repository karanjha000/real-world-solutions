import 'dart:io';
import 'package:postgres/postgres.dart';
import 'package:serverpod/serverpod.dart';

class DatabaseConnection {
  static PostgreSQLConnection? _connection;

  static Future<PostgreSQLConnection> getConnection() async {
    if (_connection != null && _connection!.isClosed == false) {
      return _connection!;
    }

    final host = Platform.environment['DB_HOST'] ?? 'localhost';
    final port = int.tryParse(Platform.environment['DB_PORT'] ?? '5432') ?? 5432;
    final database = Platform.environment['DB_NAME'] ?? 'dishdecide';
    final username = Platform.environment['DB_USER'] ?? 'postgres';
    final password = Platform.environment['DB_PASSWORD'] ?? '';

    _connection = PostgreSQLConnection(host, port, database, username: username, password: password);

    try {
      await _connection!.open();
      Serverpod().addLog(
        LogEntry(
          level: LogLevel.info,
          message: 'Database connected: $database@$host:$port',
          time: DateTime.now(),
        ),
      );
    } catch (e) {
      Serverpod().addLog(
        LogEntry(
          level: LogLevel.error,
          message: 'Database connection failed: $e',
          time: DateTime.now(),
        ),
      );
      rethrow;
    }

    return _connection!;
  }

  static Future<void> close() async {
    if (_connection != null) {
      await _connection!.close();
      _connection = null;
    }
  }
}
