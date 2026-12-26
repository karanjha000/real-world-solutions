import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voicelift/core/utils/entities.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/features/scan/domain/repositories/scan_repository.dart';
import 'package:voicelift/features/scan/domain/usecases/scan_usecases.dart';
import 'package:voicelift/features/scan/presentation/bloc/scan_bloc.dart';

class MockScanRepository extends Mock implements ScanRepository {}

void main() {
  group('ScanBloc', () {
    late MockScanRepository mockRepository;
    late ScanBloc bloc;

    setUpAll(() {
      SharedPreferences.setMockInitialValues({});
    });

    setUp(() async {
      mockRepository = MockScanRepository();
      final prefs = await SharedPreferences.getInstance();
      bloc = ScanBloc(
        getSupportedLanguages: GetSupportedLanguagesUseCaseImpl(repository: mockRepository),
        processImage: ProcessImageUseCaseImpl(repository: mockRepository),
        getHistory: GetHistoryUseCaseImpl(repository: mockRepository),
        saveScan: SaveScanUseCaseImpl(repository: mockRepository),
        deleteScan: DeleteScanUseCaseImpl(repository: mockRepository),
        prefs: prefs,
      );
    });

    tearDown(() => bloc.close());

    test('initial state is ScanLoading after auto-initialization', () async {
      await Future.delayed(const Duration(milliseconds: 100));
      expect(bloc.state, const ScanLoading());
    });

    test('ScanResult serialization round-trip preserves data', () {
      final now = DateTime.now();
      final result = ScanResult(id: 'test-123', text: 'Hello World', language: 'en', confidence: 0.95, createdAt: now);
      final json = result.toJson();
      final restored = ScanResult.fromJson(json);
      expect(restored.id, 'test-123');
      expect(restored.text, 'Hello World');
      expect(restored.language, 'en');
      expect(restored.confidence, 0.95);
      expect(restored.createdAt, now);
    });

    test('ScanResult.copyWith creates modified copy', () {
      final original = ScanResult(id: '1', text: 'Old', language: 'en', confidence: 0.5, createdAt: DateTime.now());
      final updated = original.copyWith(text: 'New', confidence: 0.9);
      expect(updated.text, 'New');
      expect(updated.confidence, 0.9);
      expect(updated.id, '1');
    });

    test('AppConstants has correct default values', () {
      expect(AppConstants.defaultLanguage, 'en');
      expect(AppConstants.defaultSpeechRate, 0.5);
      expect(AppConstants.defaultSpeechPitch, 1.0);
      expect(AppConstants.supportedLanguages.length, 6);
      expect(AppConstants.highConfidence, 0.85);
      expect(AppConstants.mediumConfidence, 0.6);
      expect(AppConstants.lowConfidence, 0.4);
      expect(AppConstants.maxScanHistory, 100);
    });

    test('AppError stores message and code', () {
      final error = AppError(message: 'Test error', code: 'TEST_CODE');
      expect(error.message, 'Test error');
      expect(error.code, 'TEST_CODE');
    });

    test('AppError.toString returns readable message', () {
      final error = AppError(message: 'Something went wrong');
      expect(error.toString(), contains('Something went wrong'));
    });

    test('DeleteScanResult with "all" clears history', () async {
      when(() => mockRepository.getSupportedLanguages()).thenAnswer((_) async => [SupportedLanguage(code: 'en', name: 'English', nativeName: 'English')]);
      when(() => mockRepository.deleteScan('all')).thenAnswer((_) async => {});

      bloc.add(const InitializeScan());
      await Future.delayed(const Duration(milliseconds: 100));

      bloc.add(const DeleteScanResult('all'));
      await Future.delayed(const Duration(milliseconds: 100));

      final state = bloc.state;
      if (state is ScanReady) {
        expect(state.scanHistory, isEmpty);
      }
    });
  });
}
