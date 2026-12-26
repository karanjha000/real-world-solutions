import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/core/utils/entities.dart';
import 'package:voicelift/features/scan/domain/usecases/scan_usecases.dart';

// Events
sealed class ScanEvent extends Equatable {
  const ScanEvent();
  @override List<Object?> get props => [];
}

class InitializeScan extends ScanEvent {
  const InitializeScan();
}

class StartScan extends ScanEvent {
  const StartScan();
}

class ProcessScannedImage extends ScanEvent {
  final String base64Image;
  const ProcessScannedImage(this.base64Image);
  @override List<Object?> get props => [base64Image];
}

class LoadSupportedLanguages extends ScanEvent {
  const LoadSupportedLanguages();
}

class SelectLanguage extends ScanEvent {
  final String languageCode;
  const SelectLanguage(this.languageCode);
  @override List<Object?> get props => [languageCode];
}

class SpeakText extends ScanEvent {
  final String text;
  final String languageCode;
  final double speechRate;
  final double speechPitch;
  const SpeakText({required this.text, required this.languageCode, required this.speechRate, required this.speechPitch});
  @override List<Object?> get props => [text, languageCode, speechRate, speechPitch];
}

class StopSpeaking extends ScanEvent {
  const StopSpeaking();
}

class SaveScanResult extends ScanEvent {
  final ScanResult scanResult;
  const SaveScanResult(this.scanResult);
  @override List<Object?> get props => [scanResult];
}

class DeleteScanResult extends ScanEvent {
  final String id;
  const DeleteScanResult(this.id);
  @override List<Object?> get props => [id];
}

class LoadHistory extends ScanEvent {
  const LoadHistory();
}

class UpdateSpeechSettings extends ScanEvent {
  final double rate;
  final double pitch;
  const UpdateSpeechSettings({required this.rate, required this.pitch});
  @override List<Object?> get props => [rate, pitch];
}

// States
sealed class ScanState extends Equatable {
  const ScanState();
  @override List<Object?> get props => [];
}

class ScanInitial extends ScanState {
  const ScanInitial();
}

class ScanLoading extends ScanState {
  const ScanLoading();
}

class ScanReady extends ScanState {
  final List<SupportedLanguage> languages;
  final String selectedLanguage;
  final List<ScanResult> scanHistory;
  final ScanResult? lastScanResult;
  final double speechRate;
  final double speechPitch;
  final bool isProcessing;
  final bool isSpeaking;

  const ScanReady({
    this.languages = const [],
    this.selectedLanguage = 'en',
    this.scanHistory = const [],
    this.lastScanResult,
    this.speechRate = 0.5,
    this.speechPitch = 1.0,
    this.isProcessing = false,
    this.isSpeaking = false,
  });

  ScanReady copyWith({
    List<SupportedLanguage>? languages,
    String? selectedLanguage,
    List<ScanResult>? scanHistory,
    ScanResult? lastScanResult,
    double? speechRate,
    double? speechPitch,
    bool? isProcessing,
    bool? isSpeaking,
  }) {
    return ScanReady(
      languages: languages ?? this.languages,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      scanHistory: scanHistory ?? this.scanHistory,
      lastScanResult: lastScanResult ?? this.lastScanResult,
      speechRate: speechRate ?? this.speechRate,
      speechPitch: speechPitch ?? this.speechPitch,
      isProcessing: isProcessing ?? this.isProcessing,
      isSpeaking: isSpeaking ?? this.isSpeaking,
    );
  }

  @override
  List<Object?> get props => [languages, selectedLanguage, scanHistory, lastScanResult, speechRate, speechPitch, isProcessing, isSpeaking];
}

class ScanProcessing extends ScanState {
  final String message;
  const ScanProcessing(this.message);

  @override
  List<Object?> get props => [message];
}

class ScanError extends ScanState {
  final String message;
  const ScanError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final GetSupportedLanguagesUseCase getSupportedLanguages;
  final ProcessImageUseCase processImage;
  final GetHistoryUseCase getHistory;
  final SaveScanUseCase saveScan;
  final DeleteScanUseCase deleteScan;
  final FlutterTts flutterTts;
  final SharedPreferences prefs;

  ScanBloc({
    required this.getSupportedLanguages,
    required this.processImage,
    required this.getHistory,
    required this.saveScan,
    required this.deleteScan,
    required this.prefs,
    FlutterTts? flutterTts,
  }) : flutterTts = flutterTts ?? FlutterTts(),
      super(const ScanInitial()) {
    on<InitializeScan>(_onInitialize);
    on<StartScan>(_onStartScan);
    on<ProcessScannedImage>(_onProcessScannedImage);
    on<LoadSupportedLanguages>(_onLoadLanguages);
    on<SelectLanguage>(_onSelectLanguage);
    on<SpeakText>(_onSpeakText);
    on<StopSpeaking>(_onStopSpeaking);
    on<SaveScanResult>(_onSaveScanResult);
    on<DeleteScanResult>(_onDeleteScanResult);
    on<LoadHistory>(_onLoadHistory);
    on<UpdateSpeechSettings>(_onUpdateSpeechSettings);
    add(const InitializeScan());
  }

  Future<void> _onInitialize(InitializeScan event, Emitter<ScanState> emit) async {
    emit(const ScanLoading());
    try {
      await _setupTts();
      final languages = await getSupportedLanguages();
      final savedLang = prefs.getString(AppConstants.keySelectedLanguage) ?? AppConstants.defaultLanguage;
      final rate = prefs.getDouble(AppConstants.keySpeechRate) ?? AppConstants.defaultSpeechRate;
      final pitch = prefs.getDouble(AppConstants.keySpeechPitch) ?? AppConstants.defaultSpeechPitch;
      await flutterTts.setLanguage(_getLocale(savedLang));
      await flutterTts.setSpeechRate(rate);
      await flutterTts.setPitch(pitch);
      emit(ScanReady(languages: languages, selectedLanguage: savedLang, speechRate: rate, speechPitch: pitch));
    } catch (e) {
      emit(ScanError('Failed to initialize: ${e.toString()}'));
    }
  }

  Future<void> _setupTts() async {
    await flutterTts.setSharedInstance(true);
    await flutterTts.setVolume(1.0);
    await flutterTts.setSilence(500);
  }

  Future<void> _onLoadLanguages(LoadSupportedLanguages event, Emitter<ScanState> emit) async {
    try {
      final languages = await getSupportedLanguages();
      if (state is ScanReady) {
        emit((state as ScanReady).copyWith(languages: languages));
      }
    } catch (e) { }
  }

  Future<void> _onSelectLanguage(SelectLanguage event, Emitter<ScanState> emit) async {
    await prefs.setString(AppConstants.keySelectedLanguage, event.languageCode);
    await flutterTts.setLanguage(_getLocale(event.languageCode));
    if (state is ScanReady) {
      emit((state as ScanReady).copyWith(selectedLanguage: event.languageCode));
    }
  }

  Future<void> _onStartScan(StartScan event, Emitter<ScanState> emit) async {
    emit(const ScanProcessing('Opening camera...'));
  }

  Future<void> _onProcessScannedImage(ProcessScannedImage event, Emitter<ScanState> emit) async {
    String currentLang = AppConstants.defaultLanguage;
    if (state is ScanReady) {
      currentLang = (state as ScanReady).selectedLanguage;
      emit((state as ScanReady).copyWith(isProcessing: true));
    }
    try {
      final result = await processImage(event.base64Image, currentLang);
      if (state is ScanReady) {
        emit((state as ScanReady).copyWith(isProcessing: false, lastScanResult: result));
      }
    } catch (e) {
      emit(ScanError('Failed to process image: ${e.toString()}'));
    }
  }

  Future<void> _onSpeakText(SpeakText event, Emitter<ScanState> emit) async {
    try {
      await flutterTts.setLanguage(_getLocale(event.languageCode));
      await flutterTts.setSpeechRate(event.speechRate);
      await flutterTts.setPitch(event.speechPitch);
      await flutterTts.speak(event.text);
      if (state is ScanReady) {
        emit((state as ScanReady).copyWith(isSpeaking: true));
      }
    } catch (e) {
      emit(ScanError('Failed to speak text: ${e.toString()}'));
    }
  }

  Future<void> _onStopSpeaking(StopSpeaking event, Emitter<ScanState> emit) async {
    await flutterTts.stop();
    if (state is ScanReady) {
      emit((state as ScanReady).copyWith(isSpeaking: false));
    }
  }

  Future<void> _onSaveScanResult(SaveScanResult event, Emitter<ScanState> emit) async {
    try {
      final saved = await saveScan(event.scanResult);
      if (state is ScanReady) {
        final currentHistory = List<ScanResult>.from((state as ScanReady).scanHistory);
        currentHistory.insert(0, saved);
        emit((state as ScanReady).copyWith(scanHistory: currentHistory));
      }
    } catch (e) {
      emit(ScanError('Failed to save: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteScanResult(DeleteScanResult event, Emitter<ScanState> emit) async {
    try {
      if (event.id == 'all') {
        await deleteScan('all');
        if (state is ScanReady) {
          emit((state as ScanReady).copyWith(scanHistory: <ScanResult>[]));
        }
      } else {
        await deleteScan(event.id);
        if (state is ScanReady) {
          final history = (state as ScanReady).scanHistory.where((s) => s.id != event.id).toList();
          emit((state as ScanReady).copyWith(scanHistory: history));
        }
      }
    } catch (e) {
      emit(ScanError('Failed to delete: ${e.toString()}'));
    }
  }

  Future<void> _onLoadHistory(LoadHistory event, Emitter<ScanState> emit) async {
    try {
      final history = await getHistory(null, AppConstants.defaultHistoryLimit);
      if (state is ScanReady) {
        emit((state as ScanReady).copyWith(scanHistory: history));
      }
    } catch (e) { }
  }

  Future<void> _onUpdateSpeechSettings(UpdateSpeechSettings event, Emitter<ScanState> emit) async {
    await flutterTts.setSpeechRate(event.rate);
    await flutterTts.setPitch(event.pitch);
    await prefs.setDouble(AppConstants.keySpeechRate, event.rate);
    await prefs.setDouble(AppConstants.keySpeechPitch, event.pitch);
    if (state is ScanReady) {
      emit((state as ScanReady).copyWith(speechRate: event.rate, speechPitch: event.pitch));
    }
  }

  String _getLocale(String code) {
    final map = {'en': 'en-US', 'hi': 'hi-IN', 'es': 'es-ES', 'fr': 'fr-FR', 'ar': 'ar-SA', 'zh': 'zh-CN'};
    return map[code] ?? 'en-US';
  }

  @override
  Future<void> close() async {
    await flutterTts.stop();
    return super.close();
  }
}
