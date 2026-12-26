import 'package:routemate_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// RouteMate API endpoints
class RouteMateEndpoint extends Endpoint {
  /// Register a new user with profile
  Future<User?> registerUser(Session session, String email, String name, {String? phone}) async {
    final existing = await User.findFirstByEmail(session, email);
    if (existing != null) throw Exception('User already exists');

    final user = User(email: email, name: name, phone: phone, createdAt: DateTime.now());
    await User.insert(session, user);
    return user;
  }

  /// Get user by ID
  Future<User?> getUser(Session session, int userId) async {
    return await User.findById(session, userId);
  }

  /// Update user profile with home/work locations
  Future<User?> updateUserProfile(Session session, int userId, {double? homeLat, double? homeLng, double? workLat, double? workLng, String? phone, String? name, String? profileImageUrl}) async {
    final user = await User.findById(session, userId);
    if (user == null) throw Exception('User not found');

    if (homeLat != null) user.homeLat = homeLat;
    if (homeLng != null) user.homeLng = homeLng;
    if (workLat != null) user.workLat = workLat;
    if (workLng != null) user.workLng = workLng;
    if (phone != null) user.phone = phone;
    if (name != null) user.name = name;
    if (profileImageUrl != null) user.profileImageUrl = profileImageUrl;

    await User.update(session, user);
    return user;
  }

  /// Add a commute route
  Future<CommuteRoute> addRoute(Session session, int userId, String name, double startLat, double startLng, double endLat, double endLng, String startAddress, String endAddress, TimeOfDay departureTime, TimeOfDay returnTime, List<int> daysOfWeek) async {
    final route = CommuteRoute(
      userId: userId,
      name: name,
      startLat: startLat,
      startLng: startLng,
      endLat: endLat,
      endLng: endLng,
      startAddress: startAddress,
      endAddress: endAddress,
      departureTime: departureTime,
      returnTime: returnTime,
      daysOfWeek: daysOfWeek,
      createdAt: DateTime.now(),
    );
    await CommuteRoute.insert(session, route);
    return route;
  }

  /// Get all routes for a user
  Future<List<CommuteRoute>> getUserRoutes(Session session, int userId) async {
    return await CommuteRoute.findManyByUserId(session, userId);
  }

  /// Delete a route
  Future<void> deleteRoute(Session session, int routeId, int userId) async {
    final route = await CommuteRoute.findById(session, routeId);
    if (route == null) throw Exception('Route not found');
    if (route.userId != userId) throw Exception('Unauthorized');
    await CommuteRoute.delete(session, route);
  }

  /// Find matching routes for a given route
  /// Returns top matches based on geographic proximity and schedule overlap
  Future<List<RouteMatch>> findRouteMatches(Session session, int routeId) async {
    final route = await CommuteRoute.findById(session, routeId);
    if (route == null) throw Exception('Route not found');

    // Get all active routes except the user's own routes
    final allRoutes = await CommuteRoute.findActiveRoutesExcluding(session, route.userId);

    final matches = <RouteMatch>[];

    for (final other in allRoutes) {
      // Skip if same route
      if (other.id == route.id) continue;

      // Calculate geographic overlap (Haversine-like comparison)
      final startDist = _haversineKm(route.startLat, route.startLng, other.startLat, other.startLng);
      final endDist = _haversineKm(route.endLat, route.endLng, other.endLat, other.endLng);

      // Max distance threshold: 5km for both start and end
      if (startDist > 5.0 || endDist > 5.0) continue;

      // Calculate time overlap
      final timeOverlap = _timeOverlapPercent(route.departureTime, other.departureTime);

      // Route overlap percentage
      final routeOverlap = ((1.0 - (startDist / 5.0)) + (1.0 - (endDist / 5.0))) / 2.0;

      // Combined score
      final score = (routeOverlap * 0.6 + timeOverlap * 0.4);

      if (score > 0.3) {
        // Get the other user's info
        final otherUser = await User.findById(session, other.userId);

        matches.add(RouteMatch(
          userId: other.userId,
          userName: otherUser?.name ?? 'Unknown',
          userEmail: otherUser?.email ?? '',
          similarityScore: score.clamp(0.0, 1.0),
          routeOverlapPercent: routeOverlap * 100,
          timeOverlapPercent: timeOverlap * 100,
          distanceBetweenStartPointsKm: startDist,
          distanceBetweenEndPointsKm: endDist,
        ));
      }
    }

    // Sort by similarity score descending
    matches.sort((a, b) => b.similarityScore.compareTo(a.similarityScore));

    return matches.take(20).toList();
  }

  /// Create a ride request
  Future<RideRequest> createRideRequest(Session session, int requesterId, int routeId, int partnerId, {String? notes}) async {
    final request = RideRequest(
      requesterId: requesterId,
      routeId: routeId,
      partnerId: partnerId,
      requestDate: DateTime.now(),
      notes: notes,
      createdAt: DateTime.now(),
    );
    await RideRequest.insert(session, request);
    return request;
  }

  /// Accept or reject a ride request
  Future<RideRequest?> updateRideRequest(Session session, int requestId, int userId, RideStatus status) async {
    final request = await RideRequest.findById(session, requestId);
    if (request == null) throw Exception('Request not found');
    if (request.partnerId != userId) throw Exception('Unauthorized');

    request.status = status;
    if (status == RideStatus.accepted) {
      request.acceptedDate = DateTime.now();
    } else if (status == RideStatus.rejected) {
      request.status = RideStatus.rejected;
    }
    await RideRequest.update(session, request);
    return request;
  }

  /// Get ride requests for a user (both as requester and partner)
  Future<List<RideRequest>> getRideRequests(Session session, int userId) async {
    return await RideRequest.findForUser(session, userId);
  }

  /// Complete a ride and calculate carbon savings
  Future<RideRequest?> completeRide(Session session, int requestId, int userId, double distanceKm) async {
    final request = await RideRequest.findById(session, requestId);
    if (request == null) throw Exception('Request not found');
    if (request.requesterId != userId && request.partnerId != userId) throw Exception('Unauthorized');

    request.status = RideStatus.completed;
    request.completedDate = DateTime.now();
    request.actualDistance = distanceKm;

    // Average car emits ~120g CO2 per km
    // Sharing a ride splits this: save ~60g per km per rider
    request.carbonSaved = distanceKm * 0.06;

    await RideRequest.update(session, request);
    return request;
  }

  /// Get carbon savings statistics for a user
  Future<CarbonStats> getCarbonStats(Session session, int userId) async {
    final completedRides = await RideRequest.findCompletedForUser(session, userId);

    double totalDistance = 0;
    double totalCarbon = 0;
    double moneySaved = 0;

    for (final ride in completedRides) {
      totalDistance += ride.actualDistance ?? 0;
      totalCarbon += ride.carbonSaved ?? 0;
      // Assume ₹8/km as average fuel cost
      moneySaved += (ride.actualDistance ?? 0) * 4.0;
    }

    // 1 tree absorbs ~21kg CO2 per year
    final treesEquivalent = (totalCarbon / 21.0).floor();

    return CarbonStats(
      userId: userId,
      totalRides: completedRides.length,
      totalDistanceKm: totalDistance,
      totalCarbonSavedKg: totalCarbon,
      totalMoneySaved: moneySaved,
      treesEquivalent: treesEquivalent,
    );
  }

  // Haversine formula for distance between two lat/lng points in km
  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadius = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) *
            sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRad(double deg) => deg * pi / 180.0;

  // Calculate time overlap percentage
  double _timeOverlapPercent(TimeOfDay t1, TimeOfDay t2) {
    final m1 = t1.hour * 60 + t1.minute;
    final m2 = t2.hour * 60 + t2.minute;
    final diff = (m1 - m2).abs();
    const threshold = 30; // 30 minutes tolerance
    if (diff <= threshold) return 1.0;
    if (diff <= 120) return 1.0 - (diff - threshold) / 90.0;
    return 0.0;
  }
}
