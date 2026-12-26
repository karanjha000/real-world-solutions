import 'dart:io';
import 'package:serverpod/serverpod.dart';
import '../src/protocol.dart';

Future<void> main() async {
  final pod = Serverpod(
    Protocol(),
    Protocol.initializeEndpoints,
    port: int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080,
  );

  print('MediTrack AI Serverpod backend running on port ${pod.port}');
  await pod.start();
}
