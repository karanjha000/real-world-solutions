import 'dart:io';
import 'package:serverpod/serverpod.dart';

class Protocol extends ServerpodProtocol {
  final Endpoints endpoints;

  Protocol(this.endpoints);

  @override
  List<Endpoint> get endpointDefinitions => [
    SoundscapeEndpointDefinition(),
    UserEndpointDefinition(),
    AnalyticsEndpointDefinition(),
  ];
}

class Endpoints {
  final soundscape = SoundscapeEndpoint();
  final user = UserEndpoint();
  final analytics = AnalyticsEndpoint();
}

class SoundscapeEndpointDefinition extends EndpointDefinition {
  SoundscapeEndpointDefinition()
      : super(
          name: 'soundscapes',
          endpoint: SoundscapeEndpoint(),
        );
}

class UserEndpointDefinition extends EndpointDefinition {
  UserEndpointDefinition()
      : super(
          name: 'users',
          endpoint: UserEndpoint(),
        );
}

class AnalyticsEndpointDefinition extends EndpointDefinition {
  AnalyticsEndpointDefinition()
      : super(
          name: 'analytics',
          endpoint: AnalyticsEndpoint(),
        );
}
