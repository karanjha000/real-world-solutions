import 'package:flutter/material.dart';
import 'package:cropwise_flutter/models/crop.dart';

class AdvisoryResult {
  final Crop crop;
  final int suitabilityScore; // 0-100
  final int estimatedProfitPerAcre;
  final String reasoning;
  final String recommendation; // 'Highly Recommended', 'Good Fit', 'Possible', 'Not Recommended'

  const AdvisoryResult({
    required this.crop,
    required this.suitabilityScore,
    required this.estimatedProfitPerAcre,
    required this.reasoning,
    required this.recommendation,
  });

  factory AdvisoryResult.fromJson(Map<String, dynamic> json) {
    return AdvisoryResult(
      crop: Crop.fromJson(json['crop'] as Map<String, dynamic>),
      suitabilityScore: json['suitabilityScore'] as int,
      estimatedProfitPerAcre: json['estimatedProfitPerAcre'] as int,
      reasoning: json['reasoning'] as String,
      recommendation: json['recommendation'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'crop': crop.toJson(),
    'suitabilityScore': suitabilityScore,
    'estimatedProfitPerAcre': estimatedProfitPerAcre,
    'reasoning': reasoning,
    'recommendation': recommendation,
  };

  Color get recommendationColor {
    switch (recommendation) {
      case 'Highly Recommended': return const Color(0xFF2E7D32);
      case 'Good Fit': return const Color(0xFF43A047);
      case 'Possible': return const Color(0xFFFF8F00);
      case 'Not Recommended': return const Color(0xFFD32F2F);
      default: return Colors.grey;
    }
  }

  IconData get recommendationIcon {
    switch (recommendation) {
      case 'Highly Recommended': return Icons.check_circle;
      case 'Good Fit': return Icons.thumb_up;
      case 'Possible': return Icons.warning_amber;
      case 'Not Recommended': return Icons.cancel;
      default: return Icons.help_outline;
    }
  }
}
