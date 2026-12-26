import 'package:routemate_server/routemate_server.dart';
import 'package:serverpod/serverpod.dart';

Future<void> main(List<String> args) async {
  // This sets up a log filter that discards all log messages. This is
  // useful if you want to reduce noise in your logs.
  // Logs are handled by individual Serverpod endpoints.
  // You can remove this filter to see all logs. Learn more: https://docs.serverpod.dev
  Logging.filter = WhitelistingLogFilter([]);

  // We configure the serverpod server. All configuration files are
  // found in the config/ directory. Learn more: https://docs.serverpod.dev
  final server = await Serverpod.create(
    name: 'routemate',
    config: ServerpodConfig.fromConfigFile(),
    endpoints: {RouteMateProtocol: RouteMateEndpoint()},
  );

  // Optionally force the global database to connect on startup. This is
  // useful for migrations or to ensure the database is available.
  // await server.databaseConnection.connect();

  // Start the server. This is a blocking call and will keep the server
  // running until you stop it.
  await server.start();
}
