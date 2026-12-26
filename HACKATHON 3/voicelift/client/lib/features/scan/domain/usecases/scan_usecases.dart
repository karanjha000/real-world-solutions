import '../../../../core/utils/entities.dart';
import '../repositories/scan_repository.dart';

abstract class GetSupportedLanguagesUseCase {
  Future<List<SupportedLanguage>> call();
}

class GetSupportedLanguagesUseCaseImpl implements GetSupportedLanguagesUseCase {
  final ScanRepository repository;
  GetSupportedLanguagesUseCaseImpl({required this.repository});
  @override Future<List<SupportedLanguage>> call() => repository.getSupportedLanguages();
}

abstract class ProcessImageUseCase {
  Future<ScanResult> call(String base64Image, String language);
}

class ProcessImageUseCaseImpl implements ProcessImageUseCase {
  final ScanRepository repository;
  ProcessImageUseCaseImpl({required this.repository});
  @override Future<ScanResult> call(String base64Image, String language) => repository.processImage(base64Image, language);
}

abstract class GetHistoryUseCase {
  Future<List<ScanResult>> call(String? userId, int limit);
}

class GetHistoryUseCaseImpl implements GetHistoryUseCase {
  final ScanRepository repository;
  GetHistoryUseCaseImpl({required this.repository});
  @override Future<List<ScanResult>> call(String? userId, int limit) => repository.getHistory(userId, limit);
}

abstract class SaveScanUseCase {
  Future<ScanResult> call(ScanResult scanResult);
}

class SaveScanUseCaseImpl implements SaveScanUseCase {
  final ScanRepository repository;
  SaveScanUseCaseImpl({required this.repository});
  @override Future<ScanResult> call(ScanResult scanResult) => repository.saveScan(scanResult);
}

abstract class DeleteScanUseCase {
  Future<void> call(String id);
}

class DeleteScanUseCaseImpl implements DeleteScanUseCase {
  final ScanRepository repository;
  DeleteScanUseCaseImpl({required this.repository});
  @override Future<void> call(String id) => repository.deleteScan(id);
}
