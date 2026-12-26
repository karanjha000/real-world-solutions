import 'package:equatable/equatable.dart';
import '../../../../../core/utils/entities.dart';

abstract class ScanRepository extends Equatable {
  Future<List<SupportedLanguage>> getSupportedLanguages();
  Future<ScanResult> processImage(String base64Image, String language);
  Future<List<ScanResult>> getHistory(String? userId, int limit);
  Future<ScanResult> saveScan(ScanResult scanResult);
  Future<void> deleteScan(String id);
  Future<void> clearHistory(String? userId);
  @override List<Object?> get props => [];
}
