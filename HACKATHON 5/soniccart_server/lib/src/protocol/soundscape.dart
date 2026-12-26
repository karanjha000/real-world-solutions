import 'dart:convert';

class Soundscape {
  final int? id;
  final int userId;
  final double latitude;
  final double longitude;
  final String label;
  final double confidence;
  final double? decibelLevel;
  final double durationSeconds;
  final String? description;
  final List<String> tags;
  final DateTime recordedAt;
  final String? city;
  final int upvotes;
  final DateTime createdAt;

  Soundscape({
    this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.confidence,
    this.decibelLevel,
    required this.durationSeconds,
    this.description,
    required this.tags,
    required this.recordedAt,
    this.city,
    required this.upvotes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'latitude': latitude,
    'longitude': longitude,
    'label': label,
    'confidence': confidence,
    'decibelLevel': decibelLevel,
    'durationSeconds': durationSeconds,
    'description': description,
    'tags': tags,
    'recordedAt': recordedAt.toIso8601String(),
    'city': city,
    'upvotes': upvotes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Soundscape.fromJson(Map<String, dynamic> json) => Soundscape(
    id: json['id'] as int?,
    userId: json['userId'] as int,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    label: json['label'] as String,
    confidence: (json['confidence'] as num).toDouble(),
    decibelLevel: json['decibelLevel'] != null ? (json['decibelLevel'] as num).toDouble() : null,
    durationSeconds: (json['durationSeconds'] as num).toDouble(),
    description: json['description'] as String?,
    tags: (json['tags'] as List).cast<String>(),
    recordedAt: DateTime.parse(json['recordedAt'] as String),
    city: json['city'] as String?,
    upvotes: json['upvotes'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
