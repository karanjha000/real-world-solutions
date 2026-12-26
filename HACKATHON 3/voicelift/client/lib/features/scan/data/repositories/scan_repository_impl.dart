import '../../../../core/utils/entities.dart';
import '../../domain/repositories/scan_repository.dart';
import '../datasources/scan_remote_datasource.dart';

class ScanRepositoryImpl extends ScanRepository {
  final ScanRemoteDataSource remoteDataSource;
  ScanRepositoryImpl({required this.remoteDataSource});
  @override Future<List<SupportedLanguage>> getSupportedLanguages() => remoteDataSource.getSupportedLanguages();
  @override Future<ScanResult> processImage(String base64Image, String language) => remoteDataSource.processImage(base64Image, language);
  @override Future<List<ScanResult>> getHistory(String? userId, int limit) => remoteDataSource.getHistory(userId, limit);
  @override Future<ScanResult> saveScan(ScanResult scanResult) => remoteDataSource.saveScan(scanResult);
  @override Future<void> deleteScan(String id) => remoteDataSource.deleteScan(id);
  @override Future<void> clearHistory(String? userId) => remoteDataSource.clearHistory(userId);
}
