# MediTrack AI - Docker Configuration for Serverpod Cloud
FROM dart:3.6-sdk

WORKDIR /app

COPY pubspec.yaml ./
RUN dart pub get

COPY lib/ ./lib/
COPY bin/ ./bin/
COPY config/ ./config/

EXPOSE 8080

CMD ["dart", "run", "bin/main.dart"]
