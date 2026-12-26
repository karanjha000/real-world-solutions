// RouteMate Data Models
// Serializable entities used across the Serverpod backend and Flutter client

import 'package:serverpod/serverpod.dart';

// User model representing a RouteMate user
class User extends SerializableEntity {
  int? id;
  String email;
  String name;
  String? phone;
  double? homeLat;
  double? homeLng;
  double? workLat;
  double? workLng;
  String? profileImageUrl;
  DateTime? createdAt;
  bool isActive;

  User({
    this.id,
    required this.email,
    required this.name,
    this.phone,
    this.homeLat,
    this.homeLng,
    this.workLat,
    this.workLng,
    this.profileImageUrl,
    this.createdAt,
    this.isActive = true,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'email': email,
      'name': name,
      if (phone != null) 'phone': phone,
      if (homeLat != null) 'homeLat': homeLat,
      if (homeLng != null) 'homeLng': homeLng,
      if (workLat != null) 'workLat': workLat,
      if (workLng != null) 'workLng': workLng,
      if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      email: json['email'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      homeLat: json['homeLat'] as double?,
      homeLng: json['homeLng'] as double?,
      workLat: json['workLat'] as double?,
      workLng: json['workLng'] as double?,
      profileImageUrl: json['profileImageUrl'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

// Commute route model
class CommuteRoute extends SerializableEntity {
  int? id;
  int userId;
  String name;
  double startLat;
  double startLng;
  double endLat;
  double endLng;
  String startAddress;
  String endAddress;
  TimeOfDay departureTime;
  TimeOfDay returnTime;
  List<int> daysOfWeek; // 1=Monday, 7=Sunday
  DateTime? createdAt;
  bool isActive;

  CommuteRoute({
    this.id,
    required this.userId,
    required this.name,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    required this.startAddress,
    required this.endAddress,
    required this.departureTime,
    required this.returnTime,
    required this.daysOfWeek,
    this.createdAt,
    this.isActive = true,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'startLat': startLat,
      'startLng': startLng,
      'endLat': endLat,
      'endLng': endLng,
      'startAddress': startAddress,
      'endAddress': endAddress,
      'departureTime': {'hour': departureTime.hour, 'minute': departureTime.minute},
      'returnTime': {'hour': returnTime.hour, 'minute': returnTime.minute},
      'daysOfWeek': daysOfWeek,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory CommuteRoute.fromJson(Map<String, dynamic> json) {
    return CommuteRoute(
      id: json['id'] as int?,
      userId: json['userId'] as int,
      name: json['name'] as String,
      startLat: json['startLat'] as double,
      startLng: json['startLng'] as double,
      endLat: json['endLat'] as double,
      endLng: json['endLng'] as double,
      startAddress: json['startAddress'] as String,
      endAddress: json['endAddress'] as String,
      departureTime: TimeOfDay(
        hour: (json['departureTime']['hour'] as int),
        minute: (json['departureTime']['minute'] as int),
      ),
      returnTime: TimeOfDay(
        hour: (json['returnTime']['hour'] as int),
        minute: (json['returnTime']['minute'] as int),
      ),
      daysOfWeek: List<int>.from(json['daysOfWeek'] as List),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

// Ride request model
class RideRequest extends SerializableEntity {
  int? id;
  int requesterId;
  int routeId;
  int partnerId;
  RideStatus status;
  DateTime requestDate;
  DateTime? acceptedDate;
  DateTime? completedDate;
  String? notes;
  double? actualDistance;
  double? carbonSaved;
  DateTime? createdAt;

  RideRequest({
    this.id,
    required this.requesterId,
    required this.routeId,
    required this.partnerId,
    this.status = RideStatus.pending,
    required this.requestDate,
    this.acceptedDate,
    this.completedDate,
    this.notes,
    this.actualDistance,
    this.carbonSaved,
    this.createdAt,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'requesterId': requesterId,
      'routeId': routeId,
      'partnerId': partnerId,
      'status': status.toString().split('.').last,
      'requestDate': requestDate.toIso8601String(),
      if (acceptedDate != null) 'acceptedDate': acceptedDate!.toIso8601String(),
      if (completedDate != null) 'completedDate': completedDate!.toIso8601String(),
      if (notes != null) 'notes': notes,
      if (actualDistance != null) 'actualDistance': actualDistance,
      if (carbonSaved != null) 'carbonSaved': carbonSaved,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  factory RideRequest.fromJson(Map<String, dynamic> json) {
    return RideRequest(
      id: json['id'] as int?,
      requesterId: json['requesterId'] as int,
      routeId: json['routeId'] as int,
      partnerId: json['partnerId'] as int,
      status: RideStatus.values.firstWhere(
        (s) => s.toString().split('.').last == json['status'],
        orElse: () => RideStatus.pending,
      ),
      requestDate: DateTime.parse(json['requestDate'] as String),
      acceptedDate: json['acceptedDate'] != null ? DateTime.parse(json['acceptedDate'] as String) : null,
      completedDate: json['completedDate'] != null ? DateTime.parse(json['completedDate'] as String) : null,
      notes: json['notes'] as String?,
      actualDistance: json['actualDistance'] as double?,
      carbonSaved: json['carbonSaved'] as double?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
    );
  }
}

enum RideStatus { pending, accepted, rejected, completed, cancelled }

// Match result returned by route matching algorithm
class RouteMatch implements SerializableEntity {
  int userId;
  String userName;
  String userEmail;
  double similarityScore; // 0.0 to 1.0
  double routeOverlapPercent;
  double timeOverlapPercent;
  double distanceBetweenStartPointsKm;
  double distanceBetweenEndPointsKm;
  String? sharedStartAddress;
  String? sharedEndAddress;

  RouteMatch({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.similarityScore,
    required this.routeOverlapPercent,
    required this.timeOverlapPercent,
    required this.distanceBetweenStartPointsKm,
    required this.distanceBetweenEndPointsKm,
    this.sharedStartAddress,
    this.sharedEndAddress,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'similarityScore': similarityScore,
      'routeOverlapPercent': routeOverlapPercent,
      'timeOverlapPercent': timeOverlapPercent,
      'distanceBetweenStartPointsKm': distanceBetweenStartPointsKm,
      'distanceBetweenEndPointsKm': distanceBetweenEndPointsKm,
      if (sharedStartAddress != null) 'sharedStartAddress': sharedStartAddress,
      if (sharedEndAddress != null) 'sharedEndAddress': sharedEndAddress,
    };
  }

  factory RouteMatch.fromJson(Map<String, dynamic> json) {
    return RouteMatch(
      userId: json['userId'] as int,
      userName: json['userName'] as String,
      userEmail: json['userEmail'] as String,
      similarityScore: json['similarityScore'] as double,
      routeOverlapPercent: json['routeOverlapPercent'] as double,
      timeOverlapPercent: json['timeOverlapPercent'] as double,
      distanceBetweenStartPointsKm: json['distanceBetweenStartPointsKm'] as double,
      distanceBetweenEndPointsKm: json['distanceBetweenEndPointsKm'] as double,
      sharedStartAddress: json['sharedStartAddress'] as String?,
      sharedEndAddress: json['sharedEndAddress'] as String?,
    );
  }
}

// Carbon savings stats
class CarbonStats implements SerializableEntity {
  int userId;
  int totalRides;
  double totalDistanceKm;
  double totalCarbonSavedKg;
  double totalMoneySaved;
  int treesEquivalent;

  CarbonStats({
    required this.userId,
    required this.totalRides,
    required this.totalDistanceKm,
    required this.totalCarbonSavedKg,
    required this.totalMoneySaved,
    required this.treesEquivalent,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'totalRides': totalRides,
      'totalDistanceKm': totalDistanceKm,
      'totalCarbonSavedKg': totalCarbonSavedKg,
      'totalMoneySaved': totalMoneySaved,
      'treesEquivalent': treesEquivalent,
    };
  }

  factory CarbonStats.fromJson(Map<String, dynamic> json) {
    return CarbonStats(
      userId: json['userId'] as int,
      totalRides: json['totalRides'] as int,
      totalDistanceKm: json['totalDistanceKm'] as double,
      totalCarbonSavedKg: json['totalCarbonSavedKg'] as double,
      totalMoneySaved: json['totalMoneySaved'] as double,
      treesEquivalent: json['treesEquivalent'] as int,
    );
  }
}

// Simple TimeOfDay class for serialization
class TimeOfDay implements SerializableEntity {
  final int hour;
  final int minute;

  const TimeOfDay({required this.hour, required this.minute});

  @override
  Map<String, dynamic> toJson() => {'hour': hour, 'minute': minute};

  factory TimeOfDay.fromJson(Map<String, dynamic> json) =>
      TimeOfDay(hour: json['hour'] as int, minute: json['minute'] as int);
}
