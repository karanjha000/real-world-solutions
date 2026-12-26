import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/features/scan/presentation/bloc/scan_bloc.dart';

class SpeechControls extends StatelessWidget {
  final ValueChanged<double> onRateChanged;
  const SpeechControls({super.key, required this.onRateChanged});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScanBloc, ScanState>(
      builder: (context, state) {
        if (state is! ScanReady) return const SizedBox.shrink();
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text('Speech Rate: ${state.speechRate.toStringAsFixed(1)}x', style: AppTextStyles.labelLarge),
                  ],
                ),
                Slider(value: state.speechRate, min: 0.1, max: 1.0, divisions: 10, label: '${state.speechRate.toStringAsFixed(1)}x', onChanged: onRateChanged),
              ],
            ),
          ),
        );
      },
    );
  }
}
