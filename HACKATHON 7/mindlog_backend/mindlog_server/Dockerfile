FROM dart:stable AS build

WORKDIR /app

# Install dependencies
COPY pubspec.yaml .
RUN dart pub get

# Copy source and build
COPY lib ./lib
COPY bin ./bin
RUN dart compile kernel bin/main.dart bin/main.dart.aot

# Deploy minimal runtime image
FROM dart:stable-slim
WORKDIR /app
COPY --from=build /app/bin/main.dart.aot /app/main.dart.aot

EXPOSE 8080

CMD ["dart", "main.dart.aot"]
