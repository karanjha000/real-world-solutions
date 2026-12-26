import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/features/scan/presentation/bloc/scan_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('VoiceLift'),
            expandedHeight: 140,
            floating: false,
            pinned: true,
            bottom: PreferredSize(preferredSize: const Size.fromHeight(20), child: Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('See the world through sound', style: TextStyle(color: Colors.white70, fontSize: 14)))),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 56, height: 56,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(Icons.visibility_off_rounded, color: AppColors.primary, size: 32),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Welcome', style: AppTextStyles.titleMedium),
                                    const SizedBox(height: 4),
                                    Text('Tap Scan to start reading text around you', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions
                  Text('Quick Actions', style: AppTextStyles.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _QuickActionCard(icon: Icons.camera_alt, label: 'Scan Text', color: AppColors.primary, onTap: () {
                        context.read<ScanBloc>().add(const ProcessScannedImage(""));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Go to Scan tab to start')));
                      })),
                      const SizedBox(width: 12),
                      Expanded(child: _QuickActionCard(icon: Icons.history_rounded, label: 'History', color: AppColors.secondary, onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Check History tab')));
                      })),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // How it works
                  Text('How It Works', style: AppTextStyles.titleMedium),
                  const SizedBox(height: 12),
                  _StepCard(step: 1, title: 'Open Camera', description: 'Tap the Scan tab and grant camera permission.'),
                  _StepCard(step: 2, title: 'Point at Text', description: 'Aim your camera at any printed text, sign, or document.'),
                  _StepCard(step: 3, title: 'Hear It Read', description: 'VoiceLift extracts the text and reads it aloud instantly.'),
                  _StepCard(step: 4, title: 'Save for Later', description: 'Save important scans to review or share later.'),

                  const SizedBox(height: 24),

                  // Features
                  Text('Features', style: AppTextStyles.titleMedium),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    children: [
                      _FeatureCard(icon: Icons.translate, title: 'Multi-Language', subtitle: '6 languages supported'),
                      _FeatureCard(icon: Icons.volume_up, title: 'Text-to-Speech', subtitle: 'Natural voice output'),
                      _FeatureCard(icon: Icons.history, title: 'Scan History', subtitle: 'Review past scans'),
                      _FeatureCard(icon: Icons.accessibility_new, title: 'Accessible', subtitle: 'Built for everyone'),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickActionCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final int step;
  final String title;
  final String description;
  const _StepCard({required this.step, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
          child: Center(child: Text('$step', style: const TextStyle(color: AppColors.textOnPrimary, fontWeight: FontWeight.bold, fontSize: 14))),
        ),
        title: Text(title, style: AppTextStyles.labelLarge),
        subtitle: Text(description, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _FeatureCard({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(title, style: AppTextStyles.labelLarge),
            Text(subtitle, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
