class AppUser {
  final int? id;
  final String email;
  final String displayName;
  final DateTime createdAt;
  final bool isActive;

  const AppUser({
    this.id,
    required this.email,
    required this.displayName,
    required this.createdAt,
    required this.isActive,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int?,
    email: json['email'] as String,
    displayName: json['displayName'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    isActive: json['isActive'] as bool,
  );
}
