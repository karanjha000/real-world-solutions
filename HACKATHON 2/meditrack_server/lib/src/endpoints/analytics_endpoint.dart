import 'package:serverpod/serverpod.dart';

part 'analytics_endpoint.g.dart';

class AnalyticsEndpoint extends Endpoint {
  AnalyticsEndpoint(super.serverpod);

  Future<Map<String, dynamic>> getDashboard(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final weekStart = DateTime.now().subtract(const Duration(days: 7));

    final adherenceResult = await session.conn.execute(
      '''
      SELECT COUNT(*) FILTER (WHERE status = 'taken') as taken,
             COUNT(*) as total
      FROM medication_intakes mi
      JOIN medications m ON mi.medication_id = m.id
      WHERE m.user_id = \$1 AND mi.scheduled_time >= \$2
      ''',
      parameters: [userId, weekStart.toIso8601String()],
    );

    final takenCount = int.tryParse(adherenceResult[0][0].toString()) ?? 0;
    final totalCount = int.tryParse(adherenceResult[0][1].toString()) ?? 0;
    final adherenceRate = totalCount > 0 ? ((takenCount / totalCount) * 100).round() : 0;

    final activeMedsResult = await session.conn.execute(
      'SELECT COUNT(*) FROM medications WHERE user_id = \$1 AND (end_date IS NULL OR end_date >= NOW())',
      parameters: [userId],
    );
    final activeMedications = int.tryParse(activeMedsResult[0][0].toString()) ?? 0;

    final insightsResult = await session.conn.execute(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN mi.status = 'missed' AND mi.scheduled_time >= NOW() - INTERVAL '30 days' THEN 1 ELSE 0 END), 0) as missed,
        COUNT(DISTINCT m.id) as active_meds
      FROM medications m
      LEFT JOIN medication_intakes mi ON mi.medication_id = m.id AND mi.scheduled_time >= NOW() - INTERVAL '30 days'
      WHERE m.user_id = \$1 AND (m.end_date IS NULL OR m.end_date >= NOW())
      GROUP BY m.user_id
      ''',
      parameters: [userId],
    );

    return {
      'userId': userId,
      'adherenceRate': adherenceRate,
      'totalMedications': activeMedications,
      'streakDays': 0,
      'weeklyDosesTaken': takenCount,
      'weeklyDosesTotal': totalCount,
      'upcomingMedications': [],
      'insights': {
        'missedLast30Days': int.tryParse(insightsResult[0][0].toString()) ?? 0,
        'activeMedications': int.tryParse(insightsResult[0][1].toString()) ?? 0,
      },
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }

  Future<List<Map<String, dynamic>>> getAdherenceTrend(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final days = params['days'] as int;
    final startDate = DateTime.now().subtract(Duration(days: days));

    final result = await session.conn.execute(
      '''
      SELECT DATE(mi.scheduled_time) as day,
             COUNT(*) FILTER (WHERE mi.status = 'taken') as taken,
             COUNT(*) as total
      FROM medication_intakes mi
      JOIN medications m ON mi.medication_id = m.id
      WHERE m.user_id = \$1 AND mi.scheduled_time >= \$2
      GROUP BY 1 ORDER BY 1 ASC
      ''',
      parameters: [userId, startDate.toIso8601String()],
    );

    return result.map((row) => {
      'date': row[0].toString(),
      'taken': int.tryParse(row[1].toString()) ?? 0,
      'total': int.tryParse(row[2].toString()) ?? 0,
    }).toList();
  }

  Future<Map<String, dynamic>> getHealthInsights(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final insights = <String, int>{};

    final result = await session.conn.execute(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN mi.status = 'missed' AND mi.scheduled_time >= NOW() - INTERVAL '30 days' THEN 1 ELSE 0 END), 0) as missed,
        COUNT(DISTINCT m.id) as active_meds,
        COUNT(DISTINCT CASE WHEN mi.status = 'taken' AND mi.scheduled_time >= NOW() - INTERVAL '30 days' THEN mi.medication_id END) as unique_taken
      FROM medications m
      LEFT JOIN medication_intakes mi ON mi.medication_id = m.id AND mi.scheduled_time >= NOW() - INTERVAL '30 days'
      WHERE m.user_id = \$1 AND (m.end_date IS NULL OR m.end_date >= NOW())
      GROUP BY m.user_id
      ''',
      parameters: [userId],
    );

    if (result.isNotEmpty) {
      insights['missedLast30Days'] = int.tryParse(result[0][0].toString()) ?? 0;
      insights['activeMedications'] = int.tryParse(result[0][1].toString()) ?? 0;
      insights['uniqueMedicationsTaken'] = int.tryParse(result[0][2].toString()) ?? 0;
    }

    return insights;
  }
}
