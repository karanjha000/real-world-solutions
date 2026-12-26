import 'package:serverpod/serverpod.dart';

part 'protocol.g.dart';

class Protocol extends SerializationManager {
  static Future<void> initializeEndpoints(Serverpod server) async {
    server.getEndpoint(AuthEndpoint);
    server.getEndpoint(MedicationsEndpoint);
    server.getEndpoint(AdherenceEndpoint);
    server.getEndpoint(AIScanningEndpoint);
    server.getEndpoint(AnalyticsEndpoint);
  }

  @override
  Map<Type, List<Map<String, dynamic>>?> get typeDefinitions => {};
}
