import 'package:serverpod/serverpod.dart';
import 'package:postgres/postgres.dart';
import 'endpoints.dart';

class VoiceLiftServer extends Serverpod {
  VoiceLiftServer._(ServerpodConfig config) : super(config);

  static Future<VoiceLiftServer> create() async {
    final config = ServerpodConfig(
      serverName: 'voicelift',
      serverPort: 8080,
      publicServerPort: 8080,
      database: PostgreSQLConnection(
        'localhost',
        5432,
        'voicelift_db',
        username: 'postgres',
        password: 'postgres',
      ),
    );

    final server = VoiceLiftServer._(config);
    await server.start();
    return server;
  }
}
