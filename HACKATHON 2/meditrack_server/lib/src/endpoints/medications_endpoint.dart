import 'package:serverpod/serverpod.dart';

part 'medications_endpoint.g.dart';

class MedicationsEndpoint extends Endpoint {
  MedicationsEndpoint(super.serverpod);

  Future<Map<String, dynamic>> addMedication(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final name = params['name'] as String;
    final genericName = params['genericName'] as String;
    final dosage = params['dosage'] as double;
    final unit = params['unit'] as String;
    final form = params['form'] as String;
    final frequency = params['frequency'] as String;
    final instructions = params['instructions'] as String?;
    final startDate = params['startDate'] as String?;
    final endDate = params['endDate'] as String?;
    final colorCode = params['colorCode'] as String?;

    final result = await session.conn.execute(
      '''
      INSERT INTO medications (user_id, name, generic_name, dosage, unit, form, frequency,
                              instructions, start_date, end_date, color_code, reminder_enabled,
                              created_at, updated_at)
      VALUES (\$1, \$2, \$3, \$4, \$5, \$6, \$7, \$8, \$9, \$10, \$11, true, NOW(), NOW())
      RETURNING id
      ''',
      parameters: [userId, name, genericName, dosage, unit, form, frequency, instructions, startDate, endDate, colorCode],
    );

    final id = result[0][0] as int;

    return {
      'id': id,
      'userId': userId,
      'name': name,
      'genericName': genericName,
      'dosage': dosage,
      'unit': unit,
      'form': form,
      'frequency': frequency,
      'instructions': instructions,
      'startDate': startDate,
      'endDate': endDate,
      'colorCode': colorCode,
      'reminderEnabled': true,
    };
  }

  Future<List<Map<String, dynamic>>> getUserMedications(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final result = await session.conn.execute(
      '''
      SELECT id, user_id, name, generic_name, dosage, unit, form, frequency,
             instructions, start_date, end_date, color_code, reminder_enabled,
             created_at, updated_at
      FROM medications
      WHERE user_id = \$1 AND (end_date IS NULL OR end_date >= NOW())
      ORDER BY created_at DESC
      ''',
      parameters: [userId],
    );

    return result.map((row) => {
      'id': row[0] as int,
      'userId': row[1] as int,
      'name': row[2] as String,
      'genericName': row[3] as String,
      'dosage': (row[4] as num).toDouble(),
      'unit': row[5] as String,
      'form': row[6] as String,
      'frequency': row[7] as String,
      'instructions': row[8] as String?,
      'startDate': row[9]?.toString(),
      'endDate': row[10]?.toString(),
      'colorCode': row[11] as String?,
      'reminderEnabled': row[12] as bool,
    }).toList();
  }

  Future<void> deleteMedication(Session session, Map<String, dynamic> params) async {
    final id = params['id'] as int;
    await session.conn.execute(
      'DELETE FROM medications WHERE id = \$1',
      parameters: [id],
    );
  }
}
