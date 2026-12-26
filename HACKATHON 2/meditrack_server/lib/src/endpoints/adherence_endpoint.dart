import 'package:serverpod/serverpod.dart';

part 'adherence_endpoint.g.dart';

class AdherenceEndpoint extends Endpoint {
  AdherenceEndpoint(super.serverpod);

  Future<void> recordIntake(Session session, Map<String, dynamic> params) async {
    final medicationId = params['medicationId'] as int;
    final scheduledTime = params['scheduledTime'] as String;
    final actualTime = params['actualTime'] as String?;
    final status = params['status'] as String;
    final notes = params['notes'] as String?;

    await session.conn.execute(
      '''
      INSERT INTO medication_intakes (medication_id, scheduled_time, actual_time, status, notes, created_at)
      VALUES (\$1, \$2, \$3, \$4, \$5, NOW())
      ON CONFLICT (medication_id, scheduled_time)
      DO UPDATE SET status = \$4, actual_time = \$3, notes = \$5, updated_at = NOW()
      ''',
      parameters: [medicationId, scheduledTime, actualTime, status, notes],
    );
  }

  Future<Map<String, dynamic>> getAdherenceReport(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final startDate = params['startDate'] as String;
    final endDate = params['endDate'] as String;

    final stats = await session.conn.execute(
      '''
      SELECT
        COUNT(*) as total,
        COUNT(CASE WHEN status = 'taken' THEN 1 END) as taken,
        COUNT(CASE WHEN status = 'missed' THEN 1 END) as missed,
        COUNT(CASE WHEN status = 'skipped' THEN 1 END) as skipped
      FROM medication_intakes mi
      JOIN medications m ON mi.medication_id = m.id
      WHERE m.user_id = \$1
        AND mi.scheduled_time >= \$2
        AND mi.scheduled_time <= \$3
      ''',
      parameters: [userId, startDate, endDate],
    );

    final total = int.tryParse(stats[0][0].toString()) ?? 0;
    final taken = int.tryParse(stats[0][1].toString()) ?? 0;
    final missed = int.tryParse(stats[0][2].toString()) ?? 0;
    final skipped = int.tryParse(stats[0][3].toString()) ?? 0;
    final adherenceRate = total > 0 ? ((taken / total) * 100).round() : 0;

    return {
      'userId': userId,
      'startDate': startDate,
      'endDate': endDate,
      'totalDoses': total,
      'takenDoses': taken,
      'missedDoses': missed,
      'skippedDoses': skipped,
      'adherenceRate': adherenceRate,
      'dailyTrends': [],
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }

  Future<void> logMissedDoses(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(hours: 2));

    await session.conn.execute(
      '''
      UPDATE medication_intakes mi
      SET status = 'missed', updated_at = NOW()
      FROM medications m
      WHERE mi.medication_id = m.id
        AND m.user_id = \$1
        AND mi.status = 'pending'
        AND mi.scheduled_time >= \$2
        AND mi.scheduled_time <= \$3
      ''',
      parameters: [userId, cutoff.toIso8601String(), now.toIso8601String()],
    );
  }
}
