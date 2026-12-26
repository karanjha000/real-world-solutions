import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mindlog_app/core/database.dart';
import 'package:mindlog_app/features/auth/auth_providers.dart';
import 'package:mindlog_app/features/journal/journal_providers.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _controller = TextEditingController();
  final List<Map<String, dynamic>> _entries = [];
  int _selectedMood = -1;

  final List<String> _moodOptions = ['happy', 'calm', 'anxious', 'sad', 'excited', 'neutral'];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final repo = ref.read(journalRepositoryProvider);
    await repo.loadEntries();
    setState(() {
      _entries
        ..clear()
        ..addAll(repo.getAllEntries());
    });
  }

  void _saveEntry() {
    if (_controller.text.trim().isEmpty) return;
    final mood = _selectedMood >= 0 ? _moodOptions[_selectedMood] : 'neutral';
    final repo = ref.read(journalRepositoryProvider);
    repo.addEntry(_controller.text.trim(), mood, [mood]);
    setState(() {
      _entries
        ..clear()
        ..addAll(repo.getAllEntries());
      _controller.clear();
      _selectedMood = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Journal'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () {
            ref.read(authProvider.notifier).signOut();
            context.go('/signin');
          }),
        ],
      ),
      body: _entries.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit_note_rounded, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No entries yet', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text('Tap + to write your first journal entry', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _entries.length,
              itemBuilder: (context, i) {
                final entry = _entries[i];
                final date = DateTime.parse(entry['createdAt'] as String);
                final dateStr = DateFormat.yMMMd().format(date);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: _moodIcon(entry['mood'] as String),
                    title: Text(entry['content'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(dateStr),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showWriteSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New Entry'),
      ),
    );
  }

  Icon _moodIcon(String mood) {
    final icons = {
      'happy': Icons.sentiment_very_satisfied_rounded,
      'calm': Icons.sentiment_satisfied_rounded,
      'anxious': Icons.sentiment_neutral_rounded,
      'sad': Icons.sentiment_dissatisfied_rounded,
      'excited': Icons.emoji_emotions_rounded,
      'neutral': Icons.sentiment_neutral,
    };
    final colors = {
      'happy': Colors.green,
      'calm': Colors.blue,
      'anxious': Colors.orange,
      'sad': Colors.blueGrey,
      'excited': Colors.purple,
      'neutral': Colors.grey,
    };
    return Icon(icons[mood] ?? Icons.sentiment_neutral, color: colors[mood]);
  }

  void _showWriteSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (_, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, scrollCtrl) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Text('New Entry', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      ElevatedButton(onPressed: () { _saveEntry(); Navigator.pop(context); }, child: const Text('Save')),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('How are you feeling?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: List.generate(_moodOptions.length, (i) {
                            final selected = _selectedMood == i;
                            return ChoiceChip(
                              label: Text(_moodOptions[i]),
                              selected: selected,
                              onSelected: (v) => setModal(() => _selectedMood = v ? i : -1),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        const Text('Write your thoughts...', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _controller,
                          maxLines: 10,
                          decoration: const InputDecoration(
                            hintText: 'What\'s on your mind today?',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
