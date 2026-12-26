import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? trend;
  final Color? trendColor;
  final Color? iconColor;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trend,
    this.trendColor,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor ?? const Color(0xFF2E7D32), size: 22),
              const SizedBox(height: 10),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              if (trend != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  Icon(_trendIcon, size: 14, color: trendColor ?? Colors.grey),
                  const SizedBox(width: 4),
                  Text(trend!, style: TextStyle(color: trendColor ?? Colors.grey, fontSize: 11, fontWeight: FontWeight.w500)),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData get _trendIcon {
    if (trend == null) return Icons.trending_flat;
    final t = trend!.toLowerCase();
    if (t.startsWith('+') || t.contains('up') || t.contains('rise')) return Icons.trending_up;
    if (t.startsWith('-') || t.contains('down') || t.contains('fall')) return Icons.trending_down;
    return Icons.trending_flat;
  }
}
