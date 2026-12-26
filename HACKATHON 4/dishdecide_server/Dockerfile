FROM dart:stable AS build

WORKDIR /app

# Copy server dependencies
COPY pubspec.yaml ./
RUN dart pub get

# Copy server source
COPY bin/ bin/
COPY lib/ lib/

# Build the server
RUN dart compile kernel bin/server.dart -o server.dill

# Runtime stage
FROM dart:stable-slim

WORKDIR /app

# Copy build artifacts
COPY --from=build /app/server.dill /app/server.dill

# Copy dependencies
COPY --from=build /root/.pub-cache /root/.pub-cache

EXPOSE 8080

CMD ["dart", "run", "/app/server.dill"]
