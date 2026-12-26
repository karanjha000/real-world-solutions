import 'package:flutter/material.dart';

class ScanResultDialog extends StatelessWidget {
  final Map<String, dynamic> scanResult;

  const ScanResultDialog({super.key, required this.scanResult});

  @override
  Widget build(BuildContext context) {
    final medications = (scanResult['medications'] as List?) ?? [];
    final interactions = (scanResult['interactions'] as List?) ?? [];
    final warnings = (scanResult['warnings'] as List?) ?? [];
    final confidence = (scanResult['confidence'] ?? 0.0) as double;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.green.shade400),
          const SizedBox(width: 8),
          const Text('Scan Complete'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: confidence,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 4),
            Text(
              'Confidence: ${(confidence * 100).round()}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (scanResult['message'] != null) ...[
              const SizedBox(height: 12),
              Text(
                scanResult['message'],
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
            const SizedBox(height: 16),
            if (medications.isNotEmpty) ...[
              Text(
                'Detected Medications (${medications.length})',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...medications.map((med) => Card(
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.medication_rounded, size: 20),
                  title: Text(med['name'] ?? 'Unknown'),
                  subtitle: Text('${med['dosage']} ${med['unit']} | ${med['frequency']}'),
                  trailing: Chip(
                    label: Text('${(med['confidence'] ?? 0.85 * 100).round()}%'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              )),
            ],
            if (interactions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Drug Interactions',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
              const SizedBox(height: 8),
              ...interactions.map((interaction) {
                final severity = interaction['severity'] ?? 'moderate';
                return Card(
                  color: severity == 'high'
                      ? Colors.red.shade50
                      : Colors.orange.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              severity == 'high'
                                  ? Icons.warning_rounded
                                  : Icons.info_rounded,
                              size: 16,
                              color: severity == 'high'
                                  ? Colors.red
                                  : Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${interaction['drug1']} + ${interaction['drug2']}',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(interaction['description'] ?? '', style: const TextStyle(fontSize: 12)),
                        if (interaction['recommendation'] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              interaction['recommendation'],
                              style: TextStyle(
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
            if (warnings.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.amber.shade700, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    'Warnings',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ...warnings.map((w) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 12)),
                    Expanded(child: Text(w, style: const TextStyle(fontSize: 12))),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Medications added to your list')),
            );
          },
          child: const Text('Add to List'),
        ),
      ],
    );
  }
}
