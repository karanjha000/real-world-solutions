import 'package:flutter/material.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/utils/entities.dart';
import 'package:voicelift/core/constants/app_constants.dart';

class ScanResultWidget extends StatelessWidget {
  final ScanResult result;
  final VoidCallback onSpeak;
  final VoidCallback onSave;
  final bool isSpeaking;
  const ScanResultWidget({super.key, required this.result, required this.onSpeak, required this.onSave, required this.isSpeaking});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                const SizedBox(width: 8),
                Text('Text Extracted', style: AppTextStyles.labelLarge.copyWith(color: AppColors.success)),
                const Spacer(),
                _ConfidenceChip(confidence: result.confidence),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.grey100, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.grey200)),
              child: Text(result.text, style: AppTextStyles.bodyMedium.copyWith(height: 1.6)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onSpeak,
                    icon: Icon(isSpeaking ? Icons.stop_rounded : Icons.play_arrow_rounded),
                    label: Text(isSpeaking ? 'Stop' : 'Listen'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSave,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfidenceChip extends StatelessWidget {
  final double confidence;
  const _ConfidenceChip({required this.confidence});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    if (confidence >= AppConstants.highConfidence) { color = AppColors.success; label = 'High'; }
    else if (confidence >= AppConstants.mediumConfidence) { color = AppColors.warning; label = 'Medium'; }
    else { color = AppColors.error; label = 'Low'; }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.3))),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}
