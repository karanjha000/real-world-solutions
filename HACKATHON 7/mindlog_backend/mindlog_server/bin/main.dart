import 'package:serverpod/serverpod.dart';

import 'src/endpoints/mindlog.dart';

Future<void> main(List<String> args) async {
  // Initialize the Serverpod server
  final server = Server(
    config: ServerConfig(
      serverAddresses: [
        ServerAddress(
          host: '0.0.0.0',
          port: 8080,
        ),
      ],
      logLevel: LogLevel.verbose,
      logFormat: LogFormat.console,
    ),
  );

  // Register endpoints
  server.addEndpoint(MindLogEndpoints());

  // Start the server
  await server.start();
  logVerbose('MindLog server running on port 8080');
  logVerbose('Serverpod Cloud project: mindlog-server');
}
