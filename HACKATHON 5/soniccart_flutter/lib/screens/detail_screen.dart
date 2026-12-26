import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/soundscape.dart';
import '../services/api_service.dart';
import '../widgets/helpers.dart';

class DetailScreen extends StatefulWidget {
  final Soundscape soundscape;
  const DetailScreen({super.key, required this.soundscape});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int _upvotes = 0;

  @override
  void initState() {
    super.initState();
    _upvotes = widget.soundscape.upvotes;
  }

  Future<void> _handleUpvote() async {
    await ApiService.upvote(widget.soundscape.id!);
    setState(() => _upvotes++);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Upvoted! $_upvotes total'),
        backgroundColor: const Color(0xFF6C5CE7),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareSoundscape() async {
    await Clipboard.setData(
      ClipboardData(
        text: '🎵 ${formatLabel(widget.soundscape.label)} at ${widget.soundscape.latitude.toStringAsFixed(4)}, ${widget.soundscape.longitude.toStringAsFixed(4)} — ${widget.soundscape.description ?? 'SonicCart soundscape'}',
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied to clipboard!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.soundscape;
    final db = s.decibelLevel;
    final dbColor = db != null && db > 70
        ? const Color(0xFFFF6B6B)
        : db != null && db > 55
            ? const Color(0xFFFECA57)
            : const Color(0xFF55EFC4);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(onPressed: _shareSoundscape, icon: const Icon(Icons.share_rounded)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero
            Container(
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [labelToColor(s.label), labelToColor(s.label).withOpacity(0.3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(labelToEmoji(s.label), style: const TextStyle(fontSize: 72)),
                    const SizedBox(height: 12),
                    Text(formatLabel(s.label), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    Text('${(s.confidence * 100).toInt()}% confidence', style: TextStyle(color: Colors.white.withOpacity(0.8))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Stats row
            Row(
              children: [
                Expanded(child: _StatCard(title: 'Decibels', value: db != null ? '${db.toStringAsFixed(1)} dB' : '--', color: dbColor, icon: Icons.volume_up_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(title: 'Duration', value: '${s.durationSeconds.toInt()}s', color: const Color(0xFF6C5CE7), icon: Icons.timer_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(title: 'Upvotes', value: '$_upvotes', color: const Color(0xFFFD79A8), icon: Icons.favorite_rounded)),
              ],
            ),
            const SizedBox(height: 20),

            // Description
            if (s.description != null)
              Card(
                color: const Color(0xFF151937),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Description', style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 8),
                      Text(s.description!, style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 12),
            // Tags
            if (s.tags.isNotEmpty)
              Card(
                color: const Color(0xFF151937),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tags', style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: s.tags.map((t) => Chip(
                          label: Text(t),
                          backgroundColor: labelToColor(s.label).withOpacity(0.2),
                          labelStyle: TextStyle(color: labelToColor(s.label)),
                        )).toList(),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 12),
            // Location
            Card(
              color: const Color(0xFF151937),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Location', style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 4),
                    Text('${s.latitude.toStringAsFixed(4)}, ${s.longitude.toStringAsFixed(4)}',
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontFamily: 'monospace'),
                    ),
                    if (s.city != null) Text(s.city!, style: TextStyle(color: Colors.white.withOpacity(0.5))),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            // Upvote button
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _handleUpvote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C5CE7),
                ),
                icon: Icon(_upvotes > 0 ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 24),
                label: Text(_upvotes > 0 ? 'Upvoted ($_upvotes)' : 'Upvote', style: const TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;
  const _StatCard({required this.title, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF151937),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
          Text(title, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      ),
    );
  }
}
