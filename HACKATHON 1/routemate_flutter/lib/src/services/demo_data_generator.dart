import 'dart:math';

/// Demo data generator for hackathon presentation
/// Generates realistic demo routes and matches for showcasing the app
class DemoDataGenerator {
  static final _random = Random();

  static List<Map<String, dynamic>> generateDemoRoutes(int userId) {
    final now = DateTime.now();

    return [
      {
        'id': 1,
        'user_id': userId,
        'name': 'Office Commute',
        'start_address': 'Ashok Nagar, Gwalior',
        'end_address': 'TIT College, Gwalior',
        'start_lat': 26.2183,
        'start_lng': 78.1828,
        'end_lat': 26.2245,
        'end_lng': 78.1956,
        'departure_time': {'hour': 8, 'minute': 30},
        'return_time': {'hour': 18, 'minute': 0},
        'days_of_week': [1, 2, 3, 4, 5],
        'created_at': now.subtract(const Duration(days: 30)).toIso8601String(),
        'is_active': true,
      },
      {
        'id': 2,
        'user_id': userId,
        'name': 'Gym & Back',
        'start_address': 'Residence, Morar',
        'end_address': 'Fitness First, City Center',
        'start_lat': 26.2150,
        'start_lng': 78.1750,
        'end_lat': 26.2200,
        'end_lng': 78.1850,
        'departure_time': {'hour': 6, 'minute': 0},
        'return_time': {'hour': 7, 'minute': 30},
        'days_of_week': [1, 3, 5],
        'created_at': now.subtract(const Duration(days: 15)).toIso8601String(),
        'is_active': true,
      },
    ];
  }

  static List<Map<String, dynamic>> generateDemoMatches() {
    return [
      {
        'user_id': 101,
        'user_name': 'Priya Sharma',
        'user_email': 'priya.s@email.com',
        'similarity_score': 0.92,
        'route_overlap_percent': 95.0,
        'time_overlap_percent': 100.0,
        'distance_between_start_points_km': 0.3,
        'distance_between_end_points_km': 0.1,
      },
      {
        'user_id': 102,
        'user_name': 'Rahul Verma',
        'user_email': 'rahul.v@email.com',
        'similarity_score': 0.85,
        'route_overlap_percent': 82.0,
        'time_overlap_percent': 90.0,
        'distance_between_start_points_km': 1.2,
        'distance_between_end_points_km': 0.8,
      },
      {
        'user_id': 103,
        'user_name': 'Anjali Gupta',
        'user_email': 'anjali.g@email.com',
        'similarity_score': 0.78,
        'route_overlap_percent': 75.0,
        'time_overlap_percent': 85.0,
        'distance_between_start_points_km': 2.1,
        'distance_between_end_points_km': 1.5,
      },
      {
        'user_id': 104,
        'user_name': 'Mohit Singh',
        'user_email': 'mohit.s@email.com',
        'similarity_score': 0.71,
        'route_overlap_percent': 68.0,
        'time_overlap_percent': 75.0,
        'distance_between_start_points_km': 3.0,
        'distance_between_end_points_km': 2.5,
      },
      {
        'user_id': 105,
        'user_name': 'Neha Joshi',
        'user_email': 'neha.j@email.com',
        'similarity_score': 0.65,
        'route_overlap_percent': 60.0,
        'time_overlap_percent': 70.0,
        'distance_between_start_points_km': 3.5,
        'distance_between_end_points_km': 3.0,
      },
    ];
  }

  static Map<String, dynamic> calculateCarbonStats(List<Map<String, dynamic>> routes) {
    int totalRides = 0;
    double totalDistance = 0;
    double totalCarbon = 0;
    double totalMoney = 0;

    for (final route in routes) {
      // Simulate rides
      final simulatedRides = _random.nextInt(20) + 5;
      final avgDistance = _random.nextDouble() * 15 + 5; // 5-20 km

      totalRides += simulatedRides;
      totalDistance += simulatedRides * avgDistance;
      totalCarbon += simulatedRides * avgDistance * 0.06;
      totalMoney += simulatedRides * avgDistance * 4.0; // ₹4 saved per km
    }

    final treesEquivalent = (totalCarbon / 21.0).floor();

    return {
      'total_rides': totalRides,
      'total_distance_km': totalDistance.toStringAsFixed(1),
      'total_carbon_saved_kg': totalCarbon.toStringAsFixed(2),
      'total_money_saved': totalMoney.toStringAsFixed(0),
      'trees_equivalent': treesEquivalent,
    };
  }
}
