import 'package:cropwise_server/src/generated/crop_endpoints.dart';
import 'package:cropwise_server/src/generated/community_endpoints.dart';
import 'package:cropwise_server/src/generated/rest_handler.dart';
import 'package:serverpod/serverpod.dart';

Future<void> main() async {
  final password = _readDbPassword();
  final server = Server(
    config: ServerConfig(logLevel: Level.INFO),
    databaseConfig: DatabaseConfig(
      host: 'localhost',
      port: 5432,
      databaseName: 'cropwise',
      userName: 'postgres',
      password: password,
    ),
  );

  // Register primary crop/market endpoint
  final cropEndpoints = CropEndpoints();
  server.addEndpoint(cropEndpoints);
  server.registerEndpoint(Endpoint('cropEndpoint', (s) => cropEndpoints));
  server.registerEndpoint(Endpoint('marketEndpoint', (s) => cropEndpoints));

  // Register community forum endpoint
  final communityEndpoints = CommunityEndpoints();
  server.addEndpoint(communityEndpoints);
  server.registerEndpoint(
      Endpoint('communityEndpoint', (s) => communityEndpoints));

  // Advisory endpoint (placeholder; could use CropEndpoints or a dedicated class)
  final advisoryEndpoints = CropEndpoints();
  server.addEndpoint(advisoryEndpoints);
  server.registerEndpoint(
      Endpoint('advisoryEndpoint', (s) => advisoryEndpoints));

  // Register REST handler (available for use via Serverpod routing)
  // Note: RESTHandler is used directly by the server's HTTP routing layer.

  final address = await server.start();
  print('CropWise Server running on $address');
}

String _readDbPassword() {
  // Load from serverpod.yaml / environment variable
  return const String.fromEnvironment('DATABASE_PASSWORD', defaultValue: '');
}
