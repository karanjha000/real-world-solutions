import 'dart:convert';

class Favorite {
  final int? id;
  final int userId;
  final int soundscapeId;
  final DateTime createdAt;

  Favorite({
    this.id,
    required this.userId,
    required this.soundscapeId,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'soundscapeId': soundscapeId,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Favorite.fromJson(Map<String, dynamic> json) => Favorite(
    id: json['id'] as int?,
    userId: json['userId'] as int,
    soundscapeId: json['soundscapeId'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
