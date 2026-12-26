import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:voicelift/core/utils/entities.dart';

abstract class ScanRemoteDataSource {
  Future<ScanResult> processImage(String base64Image, String language);
  Future<List<ScanResult>> getHistory(String? userId, int limit);
  Future<ScanResult> saveScan(ScanResult scanResult);
  Future<void> deleteScan(String id);
  Future<void> clearHistory(String? userId);
  Future<List<SupportedLanguage>> getSupportedLanguages();
}

class ScanRemoteDataSourceImpl implements ScanRemoteDataSource {
  final http.Client httpClient;
  final String baseUrl;

  ScanRemoteDataSourceImpl({required this.httpClient, String? baseUrl})
      : baseUrl = baseUrl ?? 'http://10.0.2.2:8080';

  @override
  Future<List<SupportedLanguage>> getSupportedLanguages() async {
    try {
      final response = await httpClient.get(Uri.parse('$baseUrl/api/scan/languages'), headers: {'Content-Type': 'application/json'});
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => SupportedLanguage.fromJson(json)).toList();
      }
      throw AppError(message: 'Failed to load languages', code: 'LANGUAGES_LOAD_ERROR');
    } on SocketException {
      throw AppError(message: 'No internet connection', code: 'NO_INTERNET');
    } catch (e) {
      throw AppError(message: 'Failed to load languages: ${e.toString()}', code: 'UNKNOWN_ERROR');
    }
  }

  @override
  Future<ScanResult> processImage(String base64Image, String language) async {
    try {
      final response = await httpClient.post(
        Uri.parse('$baseUrl/api/scan/process-image'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'imageData': base64Image, 'language': language}),
      );
      if (response.statusCode == 200) {
        return ScanResult.fromJson(jsonDecode(response.body));
      }
      throw AppError(message: 'Processing failed with status ${response.statusCode}', code: 'PROCESSING_ERROR');
    } on SocketException {
      throw AppError(message: 'No internet connection', code: 'NO_INTERNET');
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError(message: 'Failed to process image: ${e.toString()}', code: 'UNKNOWN_ERROR');
    }
  }

  @override
  Future<List<ScanResult>> getHistory(String? userId, int limit) async {
    try {
      final qp = <String, String>{'limit': limit.toString()};
      if (userId != null) qp['userId'] = userId;
      final response = await httpClient.get(Uri.parse('$baseUrl/api/history/list').replace(queryParameters: qp));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ScanResult.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<ScanResult> saveScan(ScanResult scanResult) async {
    try {
      final response = await httpClient.post(Uri.parse('$baseUrl/api/history/save'), headers: {'Content-Type': 'application/json'}, body: jsonEncode(scanResult.toJson()));
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ScanResult.fromJson(jsonDecode(response.body));
      }
      throw AppError(message: 'Failed to save scan', code: 'SAVE_ERROR');
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError(message: 'Failed to save scan: ${e.toString()}', code: 'UNKNOWN_ERROR');
    }
  }

  @override
  Future<void> deleteScan(String id) async {
    try {
      final response = await httpClient.post(Uri.parse('$baseUrl/api/history/delete'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'id': id}));
      if (response.statusCode != 200) throw AppError(message: 'Failed to delete scan', code: 'DELETE_ERROR');
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError(message: 'Failed to delete scan: ${e.toString()}', code: 'UNKNOWN_ERROR');
    }
  }

  @override
  Future<void> clearHistory(String? userId) async {
    try {
      final response = await httpClient.post(Uri.parse('$baseUrl/api/history/clear'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'userId': userId}));
      if (response.statusCode != 200) throw AppError(message: 'Failed to clear history', code: 'CLEAR_ERROR');
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError(message: 'Failed to clear history: ${e.toString()}', code: 'UNKNOWN_ERROR');
    }
  }
}
