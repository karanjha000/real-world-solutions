import 'package:routemate_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// Extension methods for database access
extension UserExtension on User {
  static Future<User?> findFirstByEmail(Session session, String email) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM users WHERE email = @email LIMIT 1',
      values: {'email': email},
    );
    if (result.isEmpty) return null;
    return User.fromJson(result.first);
  }

  static Future<User?> findById(Session session, int id) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM users WHERE id = @id LIMIT 1',
      values: {'id': id},
    );
    if (result.isEmpty) return null;
    return User.fromJson(result.first);
  }

  static Future<void> insert(Session session, User user) async {
    await session.db.execute(
      'INSERT INTO users (email, name, phone, created_at, is_active) VALUES (@email, @name, @phone, @createdAt, @isActive) RETURNING id',
      values: {
        'email': user.email,
        'name': user.name,
        'phone': user.phone,
        'createdAt': user.createdAt ?? DateTime.now(),
        'isActive': user.isActive,
      },
    );
  }

  static Future<void> update(Session session, User user) async {
    await session.db.execute(
      'UPDATE users SET name=@name, phone=@phone, home_lat=@homeLat, home_lng=@homeLng, work_lat=@workLat, work_lng=@workLng, profile_image_url=@profileImageUrl WHERE id=@id',
      values: {
        'id': user.id,
        'name': user.name,
        'phone': user.phone,
        'homeLat': user.homeLat,
        'homeLng': user.homeLng,
        'workLat': user.workLat,
        'workLng': user.workLng,
        'profileImageUrl': user.profileImageUrl,
      },
    );
  }
}

extension CommuteRouteExtension on CommuteRoute {
  static Future<CommuteRoute?> findById(Session session, int id) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM commute_routes WHERE id = @id LIMIT 1',
      values: {'id': id},
    );
    if (result.isEmpty) return null;
    return CommuteRoute.fromJson(result.first);
  }

  static Future<List<CommuteRoute>> findManyByUserId(Session session, int userId) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM commute_routes WHERE user_id = @userId AND is_active = TRUE ORDER BY created_at DESC',
      values: {'userId': userId},
    );
    return result.map((r) => CommuteRoute.fromJson(r)).toList();
  }

  static Future<List<CommuteRoute>> findActiveRoutesExcluding(Session session, int excludeUserId) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM commute_routes WHERE user_id != @excludeUserId AND is_active = TRUE',
      values: {'excludeUserId': excludeUserId},
    );
    return result.map((r) => CommuteRoute.fromJson(r)).toList();
  }

  static Future<void> insert(Session session, CommuteRoute route) async {
    await session.db.execute(
      'INSERT INTO commute_routes (user_id, name, start_lat, start_lng, end_lat, end_lng, start_address, end_address, departure_time, return_time, days_of_week, created_at, is_active) VALUES (@userId, @name, @startLat, @startLng, @endLat, @endLng, @startAddress, @endAddress, @departureTime, @returnTime, @daysOfWeek, @createdAt, @isActive) RETURNING id',
      values: {
        'userId': route.userId,
        'name': route.name,
        'startLat': route.startLat,
        'startLng': route.startLng,
        'endLat': route.endLat,
        'endLng': route.endLng,
        'startAddress': route.startAddress,
        'endAddress': route.endAddress,
        'departureTime': route.departureTime.toJson(),
        'returnTime': route.returnTime.toJson(),
        'daysOfWeek': route.daysOfWeek,
        'createdAt': route.createdAt ?? DateTime.now(),
        'isActive': route.isActive,
      },
    );
  }

  static Future<void> delete(Session session, CommuteRoute route) async {
    await session.db.execute(
      'DELETE FROM commute_routes WHERE id = @id',
      values: {'id': route.id},
    );
  }
}

extension RideRequestExtension on RideRequest {
  static Future<RideRequest?> findById(Session session, int id) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM ride_requests WHERE id = @id LIMIT 1',
      values: {'id': id},
    );
    if (result.isEmpty) return null;
    return RideRequest.fromJson(result.first);
  }

  static Future<void> insert(Session session, RideRequest request) async {
    await session.db.execute(
      'INSERT INTO ride_requests (requester_id, route_id, partner_id, status, request_date, notes, created_at) VALUES (@requesterId, @routeId, @partnerId, @status, @requestDate, @notes, @createdAt) RETURNING id',
      values: {
        'requesterId': request.requesterId,
        'routeId': request.routeId,
        'partnerId': request.partnerId,
        'status': request.status.toString().split('.').last,
        'requestDate': request.requestDate,
        'notes': request.notes,
        'createdAt': request.createdAt ?? DateTime.now(),
      },
    );
  }

  static Future<void> update(Session session, RideRequest request) async {
    await session.db.execute(
      'UPDATE ride_requests SET status=@status, accepted_date=@acceptedDate, completed_date=@completedDate, actual_distance=@actualDistance, carbon_saved=@carbonSaved WHERE id=@id',
      values: {
        'id': request.id,
        'status': request.status.toString().split('.').last,
        'acceptedDate': request.acceptedDate,
        'completedDate': request.completedDate,
        'actualDistance': request.actualDistance,
        'carbonSaved': request.carbonSaved,
      },
    );
  }

  static Future<List<RideRequest>> findForUser(Session session, int userId) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM ride_requests WHERE requester_id = @userId OR partner_id = @userId ORDER BY request_date DESC',
      values: {'userId': userId},
    );
    return result.map((r) => RideRequest.fromJson(r)).toList();
  }

  static Future<List<RideRequest>> findCompletedForUser(Session session, int userId) async {
    final result = await session.db.query<List<Map<String, dynamic>>>(
      'SELECT * FROM ride_requests WHERE (requester_id = @userId OR partner_id = @userId) AND status = @status AND actual_distance IS NOT NULL',
      values: {'userId': userId, 'status': 'completed'},
    );
    return result.map((r) => RideRequest.fromJson(r)).toList();
  }
}
