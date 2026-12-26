import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/features/scan/presentation/bloc/scan_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 28),
                      const SizedBox(width: 12),
                      Text('Speech Settings', style: AppTextStyles.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<ScanBloc, ScanState>(
                    builder: (context, state) {
                      if (state is! ScanReady) return const SizedBox.shrink();
                      final ready = state;
                      return Column(
                        children: [
                          Text('Speech Rate: ${ready.speechRate.toStringAsFixed(1)}x', style: AppTextStyles.bodyMedium),
                          Slider(value: ready.speechRate, min: 0.1, max: 1.0, divisions: 10, label: '${ready.speechRate.toStringAsFixed(1)}x', onChanged: (value) {
                            context.read<ScanBloc>().add(UpdateSpeechSettings(rate: value, pitch: ready.speechPitch));
                          }),
                          Text('Speech Pitch: ${ready.speechPitch.toStringAsFixed(1)}', style: AppTextStyles.bodyMedium),
                          Slider(value: ready.speechPitch, min: 0.5, max: 2.0, divisions: 10, label: '${ready.speechPitch.toStringAsFixed(1)}', onChanged: (value) {
                            context.read<ScanBloc>().add(UpdateSpeechSettings(rate: ready.speechRate, pitch: value));
                          }),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.info_outline_rounded, color: AppColors.info),
              title: Text('About VoiceLift', style: AppTextStyles.titleMedium),
              subtitle: Text('Version 1.0.0\nBuilt for Flutter Hackathon 3.0', style: AppTextStyles.bodySmall),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.help_outline_rounded, color: AppColors.secondary),
              title: Text('How to Use', style: AppTextStyles.titleMedium),
              subtitle: Text('Point camera at text to scan and hear', style: AppTextStyles.bodySmall),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showHelpDialog(context),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.privacy_tip_outlined, color: AppColors.textSecondary),
              title: Text('Privacy Policy', style: AppTextStyles.titleMedium),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showPrivacyDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('How to Use'),
      content: const SingleChildScrollView(child: Text('1. Open the app and tap the Scan tab.\n2. Grant camera permission when prompted.\n3. Point your camera at any printed text.\n4. Tap Take Photo to capture.\n5. The extracted text will appear on screen.\n6. Tap Play to hear the text read aloud.\n7. Save important scans to your history.')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it'))],
    ));
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Privacy Policy'),
      content: const SingleChildScrollView(child: Text('VoiceLift respects your privacy. Images are processed securely and not stored permanently. Scan history is saved locally.')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ));
  }
}
