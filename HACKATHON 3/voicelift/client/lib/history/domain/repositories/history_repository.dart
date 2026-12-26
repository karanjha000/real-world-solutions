import '../../../../core/utils/entities.dart';

abstract class HistoryRepository {
  Future<List<ScanResult>> getHistory(String? userId, int limit);
  Future<ScanResult> saveScan(ScanResult scanResult);
  Future<void> deleteScan(String id);
  Future<void> clearHistory(String? userId);
}
