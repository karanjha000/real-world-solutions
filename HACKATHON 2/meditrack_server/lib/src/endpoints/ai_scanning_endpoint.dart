import 'package:serverpod/serverpod.dart';

part 'ai_scanning_endpoint.g.dart';

class AIScanningEndpoint extends Endpoint {
  AIScanningEndpoint(super.serverpod);

  Future<Map<String, dynamic>> scanPrescription(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final rawText = params['rawText'] as String;

    final validatedResult = _processPrescription(rawText);

    final insertResult = await session.conn.execute(
      '''
      INSERT INTO prescriptions (user_id, raw_text, scanned_at, confidence)
      VALUES (\$1, \$2, NOW(), \$3)
      RETURNING id
      ''',
      parameters: [userId, rawText, validatedResult['confidence']],
    );
    final prescriptionId = insertResult[0][0] as int;

    final extractedMedications = validatedResult['medications'] as List<dynamic>;
    for (final med in extractedMedications) {
      final medMap = med as Map<String, dynamic>;
      await session.conn.execute(
        '''
        INSERT INTO medications (user_id, name, generic_name, dosage, unit, form, frequency,
                                created_at, updated_at)
        VALUES (\$1, \$2, \$3, \$4, \$5, \$6, \$7, NOW(), NOW())
        ''',
        parameters: [
          userId,
          medMap['name'],
          medMap['genericName'],
          medMap['dosage'],
          medMap['unit'],
          medMap['form'],
          medMap['frequency'],
        ],
      );
    }

    await session.conn.execute(
      'INSERT INTO ai_interactions (user_id, interaction_type, input_data, output_data, confidence, created_at) VALUES (\$1, \$2, \$3, \$4, \$5, NOW())',
      parameters: [
        userId,
        'prescription_scan',
        rawText,
        validatedResult['medications'],
        validatedResult['confidence'],
      ],
    );

    return {
      'prescriptionId': prescriptionId,
      'medications': validatedResult['medications'],
      'confidence': validatedResult['confidence'],
      'rawText': rawText,
      'interactions': validatedResult['interactions'],
      'warnings': validatedResult['warnings'],
      'message': 'Prescription processed successfully with ${(validatedResult['medications'] as List).length} medications identified.',
    };
  }

  Future<Map<String, dynamic>> suggestMedicationAdjustment(Session session, Map<String, dynamic> params) async {
    final userId = params['userId'] as int;
    final periodStart = params['periodStart'] as String;
    final periodEnd = params['periodEnd'] as String;

    final history = await session.conn.execute(
      '''
      SELECT date_trunc('day', scheduled_time) as day,
             COUNT(*) as total,
             COUNT(CASE WHEN status = 'taken' THEN 1 END) as taken
      FROM medication_intakes mi
      JOIN medications m ON mi.medication_id = m.id
      WHERE m.user_id = \$1
        AND mi.scheduled_time >= \$2
        AND mi.scheduled_time < \$3
      GROUP BY 1 ORDER BY 1 DESC
      LIMIT 30
      ''',
      parameters: [userId, periodStart, periodEnd],
    );

    int total = 0;
    int taken = 0;
    for (final row in history) {
      total += int.tryParse(row[1].toString()) ?? 0;
      taken += int.tryParse(row[2].toString()) ?? 0;
    }
    final adherenceRate = total > 0 ? (taken / total) : 0.0;

    final suggestions = <String>[];
    final warnings = <String>[];

    if (adherenceRate < 0.6) {
      suggestions.add('Consider setting reminders at multiple times throughout the day.');
      suggestions.add('Link medication times with daily routines like meals or brushing teeth.');
      warnings.add('Your adherence is below 60%. Consult your healthcare provider if this continues.');
    } else if (adherenceRate >= 0.9) {
      suggestions.add('Excellent adherence! Keep up the great work.');
    } else {
      suggestions.add('Good adherence. Try to maintain this consistency.');
    }

    return {
      'suggestions': suggestions,
      'warnings': warnings,
      'adherenceRate': adherenceRate,
      'bestReminderTime': 'morning (8:00 AM)',
    };
  }

  Map<String, dynamic> _processPrescription(String rawText) {
    final textLower = rawText.toLowerCase();
    final medications = <Map<String, dynamic>>[];
    final warnings = <String>[];

    final knownDrugs = [
      {'name': 'Metformin', 'generic': 'metformin', 'dose': 500.0, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Lisinopril', 'generic': 'lisinopril', 'dose': 10.0, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Aspirin', 'generic': 'acetylsalicylic acid', 'dose': 81.0, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Atorvastatin', 'generic': 'atorvastatin', 'dose': 20.0, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Omeprazole', 'generic': 'omeprazole', 'dose': 20.0, 'unit': 'mg', 'form': 'capsule'},
      {'name': 'Amoxicillin', 'generic': 'amoxicillin', 'dose': 500.0, 'unit': 'mg', 'form': 'capsule'},
      {'name': 'Ibuprofen', 'generic': 'ibuprofen', 'dose': 400.0, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Warfarin', 'generic': 'warfarin', 'dose': 5.0, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Metoprolol', 'generic': 'metoprolol', 'dose': 25.0, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Gabapentin', 'generic': 'gabapentin', 'dose': 300.0, 'unit': 'mg', 'form': 'capsule'},
      {'name': 'Levothyroxine', 'generic': 'levothyroxine', 'dose': 50.0, 'unit': 'mcg', 'form': 'tablet'},
      {'name': 'Amlodipine', 'generic': 'amlodipine', 'dose': 5.0, 'unit': 'mg', 'form': 'tablet'},
    ];

    for (final drug in knownDrugs) {
      final name = drug['name'] as String;
      if (textLower.contains(name.toLowerCase())) {
        medications.add({
          'name': name,
          'genericName': drug['generic'],
          'dosage': drug['dose'],
          'unit': drug['unit'],
          'form': drug['form'],
          'frequency': _inferFrequency(rawText),
          'confidence': 0.88,
        });
      }
    }

    if (medications.isEmpty) {
      warnings.add('Could not identify medications with high confidence. Manual verification recommended.');
    }

    final interactions = <Map<String, dynamic>>[];
    final medNames = medications.map((m) => (m['name'] as String).toLowerCase()).toSet();

    if (medNames.contains('aspirin') && medNames.contains('warfarin')) {
      interactions.add({
        'drug1': 'Aspirin', 'drug2': 'Warfarin',
        'severity': 'high',
        'description': 'Increased bleeding risk when taken together.',
        'recommendation': 'Consult your doctor before combining.',
      });
    }
    if (medNames.contains('ibuprofen') && medNames.contains('lisinopril')) {
      interactions.add({
        'drug1': 'Ibuprofen', 'drug2': 'Lisinopril',
        'severity': 'moderate',
        'description': 'May reduce effectiveness of blood pressure medication.',
        'recommendation': 'Monitor blood pressure and consult your doctor.',
      });
    }

    return {
      'medications': medications,
      'rawText': rawText,
      'interactions': interactions,
      'warnings': warnings,
      'confidence': medications.isNotEmpty ? 0.88 : 0.40,
    };
  }

  String _inferFrequency(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('twice') || lower.contains('b.i.d')) return 'twice_daily';
    if (lower.contains('three times')) return 'three_times_daily';
    if (lower.contains('every 8')) return 'every_8_hours';
    return 'once_daily';
  }
}
