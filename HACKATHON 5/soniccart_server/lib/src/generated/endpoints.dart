import 'package:serverpod/serverpod.dart';

part 'endpoints.g.dart';

class _Endpoints extends _$Endpoints {
  @override
  void addEndpoints(Serverpod server) {
    addEndpoint(SoundscapeEndpoint(SoundscapeEndpoint()));
    addEndpoint(UserEndpoint(UserEndpoint()));
    addEndpoint(AnalyticsEndpoint(AnalyticsEndpoint()));
  }
}
