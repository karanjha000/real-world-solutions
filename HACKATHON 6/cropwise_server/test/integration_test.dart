import 'package:test/test.dart';
import 'package:cropwise_server/cropwise_server.dart';

void main() {
  test('Server initializes correctly', () {
    // Verify server configuration
    final config = ServerpodConfig();
    expect(config, isNotNull);
  });
}
