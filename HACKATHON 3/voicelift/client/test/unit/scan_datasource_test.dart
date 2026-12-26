import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:voicelift/core/utils/entities.dart';
import 'package:voicelift/features/scan/data/datasources/scan_remote_datasource.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  group('ScanRemoteDataSource', () {
    late MockHttpClient mockClient;
    late ScanRemoteDataSourceImpl dataSource;

    setUp(() {
      mockClient = MockHttpClient();
      dataSource = ScanRemoteDataSourceImpl(httpClient: mockClient);
    });

    test('getSupportedLanguages returns languages on 200', () async {
      final response = http.Response('[{"code":"en","name":"English","nativeName":"English"}]', 200);
      when(() => mockClient.get(any(), headers: any(named: 'headers'))).thenAnswer((_) async => response);

      final result = await dataSource.getSupportedLanguages();
      expect(result, hasLength(1));
      expect(result.first.code, 'en');
    });

    test('getSupportedLanguages throws AppError on SocketException', () async {
      when(() => mockClient.get(any(), headers: any(named: 'headers'))).thenThrow(const SocketException('No connection'));

      expect(() => dataSource.getSupportedLanguages(), throwsA(isA<AppError>()));
    });

    test('processImage returns ScanResult on 200', () async {
      final response = http.Response('{"id":"1","text":"Hello","language":"en","confidence":0.9,"createdAt":"2026-01-01T00:00:00Z"}', 200);
      when(() => mockClient.post(any(), headers: any(named: 'headers'), body: any(named: 'body'))).thenAnswer((_) async => response);

      final result = await dataSource.processImage('base64image', 'en');
      expect(result.text, 'Hello');
      expect(result.confidence, 0.9);
    });

    test('processImage throws AppError on 500', () async {
      final response = http.Response('Error', 500);
      when(() => mockClient.post(any(), headers: any(named: 'headers'), body: any(named: 'body'))).thenAnswer((_) async => response);

      expect(() => dataSource.processImage('base64', 'en'), throwsA(isA<AppError>()));
    });

    test('getHistory returns empty list on failure', () async {
      when(() => mockClient.get(any())).thenThrow(Exception('Network error'));

      final result = await dataSource.getHistory(null, 50);
      expect(result, isEmpty);
    });

    test('saveScan returns ScanResult on 201', () async {
      final scanResult = ScanResult(id: '1', text: 'Test', language: 'en', confidence: 0.9, createdAt: DateTime.now());
      final response = http.Response('{"id":"1","text":"Test","language":"en","confidence":0.9,"createdAt":"2026-01-01T00:00:00Z"}', 201);
      when(() => mockClient.post(any(), headers: any(named: 'headers'), body: any(named: 'body'))).thenAnswer((_) async => response);

      final result = await dataSource.saveScan(scanResult);
      expect(result.text, 'Test');
    });

    test('deleteScan succeeds on 200', () async {
      final response = http.Response('{"success":true}', 200);
      when(() => mockClient.post(any(), headers: any(named: 'headers'), body: any(named: 'body'))).thenAnswer((_) async => response);

      expect(() => dataSource.deleteScan('123'), returnsNormally);
    });

    test('clearHistory succeeds on 200', () async {
      final response = http.Response('{"success":true}', 200);
      when(() => mockClient.post(any(), headers: any(named: 'headers'), body: any(named: 'body'))).thenAnswer((_) async => response);

      expect(() => dataSource.clearHistory(null), returnsNormally);
    });
  });
}
