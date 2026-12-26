import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MoodScreen extends ConsumerStatefulWidget {
  const MoodScreen({super.key});

  @override
  ConsumerState<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends ConsumerState<MoodScreen> {
  final List<Map<String, dynamic>> _logs = [
    {'mood': 'calm', 'intensity': 7, 'note': 'Good morning meditation', 'time': '8:30 AM'},
    {'mood': 'anxious', 'intensity': 4, 'note': 'Meeting deadline pressure', 'time': '2:15 PM'},
    {'mood': 'happy', 'intensity': 9, 'note': 'Shipped the feature!', 'time': '5:00 PM'},
    {'mood': 'calm', 'intensity': 6, 'note': 'Evening walk', 'time': '7:30 PM'},
  ];
  String? _selectedMood;
  int _intensity = 5;
  final _noteCtrl = TextEditingController();

  final Map<String, IconData> _moodMap = {
    'happy': Icons.sentiment_very_satisfied_rounded,
    'calm': Icons.sentiment_satisfied_rounded,
    'anxious': Icons.sentiment_neutral_rounded,
    'sad': Icons.sentiment_dissatisfied_rounded,
    'excited': Icons.emoji_emotions_rounded,
    'neutral': Icons.sentiment_neutral,
  };

  void _logMood() {
    if (_selectedMood == null) return;
    final now = TimeOfDay.now();
    setState(() {
      _logs.insert(0, {
        'mood': _selectedMood!,
        'intensity': _intensity,
        'note': _noteCtrl.text.trim(),
        'time': '${now.hour}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}',
      });
      _noteCtrl.clear();
      _selectedMood = null;
      _intensity = 5;
    });
    // Serverpod sync: mood.logMood API call
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Tracker')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _logs.length,
              itemBuilder: (context, i) {
                final log = _logs[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _moodColor(log['mood']!).withValues(alpha: 0.2),
                      child: Icon(_moodMap[log['mood']], color: _moodColor(log['mood']!)),
                    ),
                    title: Text(log['mood'][0].toUpperCase() + log['mood'].substring(1)),
                    subtitle: Text(log['note'] ?? ''),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(log['time'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        Text('${log['intensity']}/10', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, boxShadow: [
              BoxShadow(blurRadius: 8, color: Colors.black.withValues(alpha: 0.08)),
            ]),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Log a mood', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: _moodMap.keys.map((m) {
                      final selected = _selectedMood == m;
                      return ChoiceChip(
                        label: Text(m[0].toUpperCase() + m.substring(1)),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedMood = m),
                      );
                    }).toList(),
                  ),
                  if (_selectedMood != null) ...[
                    const SizedBox(height: 12),
                    Text('Intensity: $_intensity/10'),
                    Slider(value: _intensity.toDouble(), min: 1, max: 10, divisions: 9,
                      onChanged: (v) => setState(() => _intensity = v.toInt())),
                    TextField(
                      controller: _noteCtrl,
                      decoration: const InputDecoration(hintText: 'Add a note (optional)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _logMood,
                      icon: const Icon(Icons.check),
                      label: const Text('Log Mood'),
                    ),
                  ] else
                    const SizedBox.shrink(),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _moodColor(String mood) {
    switch (mood) {
      case 'happy': return Colors.green;
      case 'calm': return Colors.blue;
      case 'anxious': return Colors.orange;
      case 'sad': return Colors.blueGrey;
      case 'excited': return Colors.purple;
      default: return Colors.grey;
    }
  }
}
