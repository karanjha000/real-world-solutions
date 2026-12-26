FROM dart:3.6-sdk AS build

WORKDIR /app

COPY pubspec.yaml .
COPY soniccart_server/pubspec.yaml soniccart_server/pubspec.yaml
RUN dart pub get

COPY . .

RUN dart compile bin/main.dart -o bin/server

FROM dart:3.6-sdk

WORKDIR /app

COPY --from=build /app/bin/server /app/server
COPY --from=build /app/migrations /app/migrations

EXPOSE 8080

CMD ["/app/server"]
