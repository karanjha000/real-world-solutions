import 'dart:io';
import 'package:serverpod/serverpod.dart';
import 'generated/endpoints.dart';
import 'generated/protocol.dart';

Future<void> main(List<String> args) async {
  final server = Server(
    config: ServerConfig(
      'VoiceLift Server',
      Protocol(
        endpoints: {
          'scan': VoiceLiftEndpoints(),
        },
      ),
    ),
  );

  await server.start();

  print('VoiceLift Server running on port ${server.port}');
  print('API endpoints:');
  print('  POST /api/scan/process-image - OCR processing');
  print('  GET  /api/scan/languages     - Supported languages');
  print('  GET  /api/history/list       - Scan history');
  print('  POST /api/history/save       - Save scan');
  print('  POST /api/history/delete     - Delete scan');
  print('  POST /api/history/clear      - Clear history');

  await server.shutdown;
}
