import 'package:serverpod/serverpod.dart';
import 'protocol.dart';

part 'protocol.g.dart';

class VoiceLiftProtocol extends Protocol {
  @override
  void defineEndpoints(EndpointGenerator endpoints) {
    endpoints.add(ScanEndpoint());
    endpoints.add(HistoryEndpoint());
  }
}

class ScanEndpoint extends Endpoint {
  @override
  bool get requireLogin => false;

  Future<ScanResult> processImage(Session session, Uint8List imageData, String language) async {
    final endpoints = session.endpoints as VoiceLiftEndpoints;
    return endpoints.processImage(session, imageData, language);
  }

  Future<List<SupportedLanguage>> getSupportedLanguages(Session session) async {
    final endpoints = session.endpoints as VoiceLiftEndpoints;
    return endpoints.getSupportedLanguages(session);
  }
}

class HistoryEndpoint extends Endpoint {
  @override
  bool get requireLogin => false;

  Future<List<ScanResult>> getHistory(Session session, String? userId, int limit) async {
    final endpoints = session.endpoints as VoiceLiftEndpoints;
    return endpoints.getHistory(session, userId, limit);
  }

  Future<ScanResult> saveScan(Session session, ScanResult scanResult) async {
    final endpoints = session.endpoints as VoiceLiftEndpoints;
    return endpoints.saveScan(session, scanResult);
  }

  Future<void> deleteScan(Session session, String id) async {
    final endpoints = session.endpoints as VoiceLiftEndpoints;
    return endpoints.deleteScan(session, id);
  }

  Future<void> clearHistory(Session session, String? userId) async {
    final endpoints = session.endpoints as VoiceLiftEndpoints;
    return endpoints.clearHistory(session, userId);
  }
}
