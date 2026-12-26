import 'dart:io';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/utils/entities.dart';
import 'package:voicelift/features/scan/domain/usecases/scan_usecases.dart';
import 'package:voicelift/features/scan/presentation/bloc/scan_bloc.dart';
import 'package:voicelift/features/scan/presentation/widgets/language_selector.dart';
import 'package:voicelift/features/scan/presentation/widgets/scan_result_widget.dart';
import 'package:voicelift/features/scan/presentation/widgets/speech_controls.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isProcessing = false;
  final FlutterTts _flutterTts = FlutterTts();
  List<CameraDescription> _cameras = [];

  @override
  void initState() {
    super.initState();
    _setupTts();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _setupTts() async {
    await _flutterTts.setSharedInstance(true);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setSilence(500);
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      final backCamera = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );
      _cameraController?.dispose();
      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() => _isCameraInitialized = true);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      await _initializeCamera();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Camera permission is required for scanning')),
      );
    }
  }

  Future<String?> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return null;
    try {
      final XFile photo = await _cameraController!.takePicture();
      final bytes = await File(photo.path).readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      debugPrint('Take picture error: $e');
      return null;
    }
  }

  Future<String?> _pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await File(image.path).readAsBytes();
        return base64Encode(bytes);
      }
    } catch (e) {
      debugPrint('Gallery pick error: $e');
    }
    return null;
  }

  Future<void> _processAndSend(String? base64Image) async {
    if (base64Image == null || _isProcessing) return;
    setState(() => _isProcessing = true);
    context.read<ScanBloc>().add(ProcessScannedImage(base64Image));
    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Text'),
        actions: [
          BlocBuilder<ScanBloc, ScanState>(
            builder: (context, state) {
              if (state is! ScanReady) return const SizedBox.shrink();
              return LanguageSelector(
                selectedCode: state.selectedLanguage,
                languages: state.languages,
                onSelected: (code) => context.read<ScanBloc>().add(SelectLanguage(code)),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Camera Preview
              Container(
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.grey200,
                  border: Border.all(color: AppColors.grey300, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _isCameraInitialized && _cameraController != null
                      ? CameraPreview(_cameraController!)
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined, size: 56, color: AppColors.grey400),
                              const SizedBox(height: 12),
                              Text(
                                _isProcessing ? 'Processing...' : 'Camera not active',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: _requestCameraPermission,
                                icon: Icon(Icons.camera, color: AppColors.primary),
                                label: Text('Enable Camera', style: TextStyle(color: AppColors.primary)),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Camera Controls
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : () async {
                        final base64Image = await _takePicture();
                        await _processAndSend(base64Image);
                      },
                      icon: _isProcessing
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOnPrimary))
                          : const Icon(Icons.camera_alt),
                      label: Text(_isProcessing ? 'Processing...' : 'Take Photo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessing ? null : () async {
                        final base64Image = await _pickFromGallery();
                        await _processAndSend(base64Image);
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Result Section
              BlocBuilder<ScanBloc, ScanState>(
                builder: (context, state) {
                  if (state is ScanReady && state.lastScanResult != null) {
                    return ScanResultWidget(
                      result: state.lastScanResult!,
                      onSpeak: () {
                        final result = state.lastScanResult!;
                        if (state.isSpeaking) {
                          context.read<ScanBloc>().add(const StopSpeaking());
                        } else {
                          context.read<ScanBloc>().add(SpeakText(
                            text: result.text,
                            languageCode: result.language,
                            speechRate: state.speechRate,
                            speechPitch: state.speechPitch,
                          ));
                        }
                      },
                      onSave: () {
                        final result = state.lastScanResult!;
                        context.read<ScanBloc>().add(SaveScanResult(result));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Scan saved to history'), behavior: SnackBarBehavior.floating),
                        );
                      },
                      isSpeaking: state.isSpeaking,
                    );
                  }
                  if (state is ScanError) {
                    return Card(
                      color: AppColors.error.withOpacity(0.08),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline_rounded, color: AppColors.error),
                            const SizedBox(width: 12),
                            Expanded(child: Text(state.message, style: const TextStyle(color: AppColors.error))),
                          ],
                        ),
                      ),
                    );
                  }
                  // Default placeholder
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Icon(Icons.document_scanner_outlined, size: 48, color: AppColors.grey400),
                          const SizedBox(height: 16),
                          Text(
                            'Point your camera at text',
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the camera button to scan',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              BlocBuilder<ScanBloc, ScanState>(
                builder: (context, state) {
                  if (state is! ScanReady) return const SizedBox.shrink();
                  return SpeechControls(
                    onRateChanged: (rate) => context.read<ScanBloc>().add(UpdateSpeechSettings(rate: rate, pitch: state.speechPitch)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
