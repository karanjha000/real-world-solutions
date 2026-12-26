import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cropwise_flutter/models/crop.dart';

class CropDetailCard extends StatelessWidget {
  final Crop crop;
  final VoidCallback? onAdvisoryTap;

  const CropDetailCard({super.key, required this.crop, this.onAdvisoryTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFE8F5E9),
                  child: Text(crop.name[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(crop.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Wrap(spacing: 8, children: [
                      Chip(label: Text(crop.category), labelStyle: const TextStyle(fontSize: 11), visualDensity: VisualDensity.compact),
                      Chip(label: Text(crop.season), labelStyle: const TextStyle(fontSize: 11), visualDensity: VisualDensity.compact),
                    ]),
                  ]),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildStat(context, Icons.grain, 'Yield', '${crop.avgYieldQuintalPerAcre} q/acre'),
                _buildStat(context, Icons.currency_rupee, 'Price', '₹${crop.avgMarketPricePerQuintal}/qtl'),
                _buildStat(context, Icons.water_drop, 'Water', '${crop.minWaterRequirementMm} mm'),
                _buildStat(context, Icons.thermostat, 'Temp', '${crop.minTemperatureC}-${crop.maxTemperatureC}°C'),
              ],
            ),
            const SizedBox(height: 16),
            Text(crop.description, style: theme.textTheme.bodyMedium),
            if (onAdvisoryTap != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onAdvisoryTap,
                  icon: const Icon(Icons.psychology),
                  label: const Text('Get Advisory for This Crop'),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildStat(BuildContext context, IconData icon, String label, String value) {
    return Expanded(
      child: Column(children: [
        Icon(icon, size: 20, color: const Color(0xFF2E7D32)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
      ]),
    );
  }
}
