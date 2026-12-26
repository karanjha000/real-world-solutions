import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/medication_provider.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  String _selectedFrequency = 'once_daily';
  String _selectedForm = 'tablet';
  String _selectedUnit = 'mg';
  bool _isAdding = false;

  final List<Map<String, String>> _frequencies = const [
    {'value': 'once_daily', 'label': 'Once Daily'},
    {'value': 'twice_daily', 'label': 'Twice Daily'},
    {'value': 'three_times_daily', 'label': 'Three Times Daily'},
    {'value': 'every_8_hours', 'label': 'Every 8 Hours'},
    {'value': 'as_needed', 'label': 'As Needed'},
  ];

  final List<Map<String, String>> _forms = const [
    {'value': 'tablet', 'label': 'Tablet'},
    {'value': 'capsule', 'label': 'Capsule'},
    {'value': 'liquid', 'label': 'Liquid'},
    {'value': 'injection', 'label': 'Injection'},
  ];

  final List<Map<String, String>> _units = const [
    {'value': 'mg', 'label': 'mg'},
    {'value': 'mcg', 'label': 'mcg'},
    {'value': 'ml', 'label': 'ml'},
    {'value': 'g', 'label': 'g'},
    {'value': 'iu', 'label': 'IU'},
  ];

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  Future<void> _loadMedications() async {
    final userId = context.read<AuthProvider>().userId;
    if (userId != null) {
      await context.read<MedicationProvider>().loadMedications(userId);
    }
  }

  Future<void> _addMedication() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final medicationProvider = context.read<MedicationProvider>();
    final userId = authProvider.userId;

    if (userId == null) return;

    setState(() => _isAdding = true);

    try {
      await medicationProvider.addMedication(
        userId: userId,
        name: _nameController.text,
        genericName: _nameController.text,
        dosage: double.tryParse(_dosageController.text) ?? 0,
        unit: _selectedUnit,
        form: _selectedForm,
        frequency: _selectedFrequency,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medication added successfully')),
        );
        _nameController.clear();
        _dosageController.clear();
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final medicationProvider = context.watch<MedicationProvider>();
    final medications = medicationProvider.medications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Medications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddDialog(),
            tooltip: 'Add Medication',
          ),
        ],
      ),
      body: medications.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.medication_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No medications yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your first medication or scan a prescription',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: medications.length,
              itemBuilder: (context, index) {
                final med = medications[index];
                final color = _parseColor(med['colorCode']);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color ?? Theme.of(context).colorScheme.primary,
                      child: Icon(Icons.medication_rounded, color: Colors.white, size: 20),
                    ),
                    title: Text(med['name'] ?? 'Unknown'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${med['dosage']} ${med['unit']} - ${med['frequency']?.replaceAll('_', ' ')}'),
                        if (med['instructions'] != null && med['instructions'].toString().isNotEmpty)
                          Text(
                            med['instructions'],
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Medication?'),
                            content: const Text('This action cannot be undone.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                            ],
                          ),
                        );
                        if (confirmed == true && med['id'] != null) {
                          await context.read<MedicationProvider>().deleteMedication(med['id']);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Medication deleted')),
                            );
                          }
                        }
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Medication'),
      ),
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Medication'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Medication Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.medication_rounded),
                  ),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dosageController,
                        decoration: const InputDecoration(
                          labelText: 'Dosage',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedUnit,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                      items: _units.map((u) => DropdownMenuItem(value: u['value'], child: Text(u['label']!))).toList(),
                      onChanged: (v) => setState(() => _selectedUnit = v!),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedForm,
                        decoration: const InputDecoration(
                          labelText: 'Form',
                          border: OutlineInputBorder(),
                        ),
                        items: _forms.map((f) => DropdownMenuItem(value: f['value'], child: Text(f['label']!))).toList(),
                        onChanged: (v) => setState(() => _selectedForm = v!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedFrequency,
                        decoration: const InputDecoration(
                          labelText: 'Frequency',
                          border: OutlineInputBorder(),
                        ),
                        items: _frequencies.map((f) => DropdownMenuItem(value: f['value'], child: Text(f['label']!))).toList(),
                        onChanged: (v) => setState(() => _selectedFrequency = v!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          if (_isAdding)
            const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()))
          else
            FilledButton(onPressed: _addMedication, child: const Text('Add')),
        ],
      ),
    );
  }

  Color? _parseColor(String? hex) {
    if (hex == null) return null;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return null;
    }
  }
}
