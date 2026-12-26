import 'dart:convert';

class User {
  final int? id;
  final String email;
  final String displayName;
  final DateTime createdAt;
  final bool isActive;

  User({
    this.id,
    required this.email,
    required this.displayName,
    required this.createdAt,
    required this.isActive,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int?,
    email: json['email'] as String,
    displayName: json['displayName'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    isActive: json['isActive'] as bool,
  );
}
