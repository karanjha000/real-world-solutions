import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/utils/entities.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/features/scan/presentation/bloc/scan_bloc.dart';
import 'package:voicelift/history/presentation/widgets/history_widgets.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: [
          BlocBuilder<ScanBloc, ScanState>(
            builder: (context, state) {
              if (state is ScanReady && state.scanHistory.isNotEmpty) {
                return IconButton(
                  onPressed: () => _showClearDialog(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: 'Clear History',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<ScanBloc, ScanState>(
        builder: (context, state) {
          if (state is! ScanReady || state.scanHistory.isEmpty) {
            return const EmptyHistoryWidget();
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<ScanBloc>().add(const LoadHistory());
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.scanHistory.length,
              itemBuilder: (context, index) {
                final scan = state.scanHistory[index];
                return HistoryItemWidget(
                  text: scan.text,
                  language: scan.language,
                  confidence: scan.confidence,
                  createdAt: scan.createdAt,
                  onTap: () => _showScanDetail(context, scan),
                  onDelete: () {
                    context.read<ScanBloc>().add(DeleteScanResult(scan.id));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Scan deleted'), behavior: SnackBarBehavior.floating),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _showScanDetail(BuildContext context, ScanResult scan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.grey300, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _ConfidenceChip(confidence: scan.confidence),
                  const SizedBox(width: 8),
                  Text(scan.language.toUpperCase(), style: AppTextStyles.caption),
                  const Spacer(),
                  Text(
                    DateFormat('MMM dd, yyyy - hh:mm a').format(scan.createdAt),
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Text(
                    scan.text,
                    style: AppTextStyles.bodyLarge.copyWith(height: 1.8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text('Are you sure you want to delete all scan history? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ScanBloc>().add(const DeleteScanResult('all'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('History cleared'), behavior: SnackBarBehavior.floating),
              );
            },
            child: Text('Clear All', style: TextStyle(color: AppColors.error)),
          ),
        ],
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
    if (confidence >= AppConstants.highConfidence) {
      color = AppColors.success;
      label = 'High';
    } else if (confidence >= AppConstants.mediumConfidence) {
      color = AppColors.warning;
      label = 'Medium';
    } else {
      color = AppColors.error;
      label = 'Low';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
