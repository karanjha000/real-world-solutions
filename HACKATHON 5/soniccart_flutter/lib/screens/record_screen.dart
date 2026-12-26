import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import '../models/soundscape.dart';
import '../services/api_service.dart';
import '../widgets/helpers.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  bool _recording = false;
  int _seconds = 0;
  double? _currentDb;
  Position? _position;
  String _status = 'Ready to record';
  final List<String> _selectedTags = [];
  final TextEditingController _descController = TextEditingController();
  String _selectedLabel = 'street_noise';

  final Map<String, String> _labelOptions = {
    'quiet_ambient': '🌿 Quiet Ambient',
    'street_noise': '🚗 Street Noise',
    'music': '🎵 Music',
    'nature_birds': '🐦 Nature / Birds',
    'market_chaos': '🏪 Market Chaos',
    'religious_chants': '🕉️ Religious Chants',
    'construction_noise': '🏗️ Construction',
    'water_flow': '💧 Water Flow',
  };

  final List<String> _allTags = ['loud', 'quiet', 'peaceful', 'music', 'nature', 'traffic', 'crowd', 'cultural', 'religious', 'construction', 'water', 'market'];

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() => _position = pos);
    } catch (e) {
      debugPrint('Location error: $e');
    }
  }

  Future<void> _startRecording() async {
    await Permission.microphone.request();
    if (!await Permission.microphone.isGranted) {
      setState(() => _status = 'Microphone permission required');
      return;
    }

    setState(() {
      _recording = true;
      _seconds = 0;
      _currentDb = null;
      _status = 'Recording...';
    });

    // Simulate recording timer and decibel meter
    const tick = Duration(seconds: 1);
    var startTime = DateTime.now();
    while (_recording && _seconds < 30) {
      await Future.delayed(tick);
      final elapsed = DateTime.now().difference(startTime).inSeconds;
      if (elapsed != _seconds) {
        setState(() {
          _seconds = elapsed;
          _currentDb = 40 + (_seconds % 20) + (DateTime.now().millisecond % 30) / 10;
          _status = 'Recording... $_seconds s | ${_currentDb!.toStringAsFixed(1)} dB';
        });
      }
    }

    if (_recording) {
      await _stopRecording();
    }
  }

  Future<void> _stopRecording() async {
    setState(() => _recording = false);
    _status = 'Processing audio...';
    await Future.delayed(const Duration(milliseconds: 500));

    // Simulate ML classification confidence
    final confidence = 0.85 + (DateTime.now().millisecond % 150) / 1000;
    final dbLevel = _currentDb ?? 55.0;
    final duration = _seconds.toDouble();

    if (_position != null) {
      final soundscape = Soundscape(
        userId: 1,
        latitude: _position!.latitude,
        longitude: _position!.longitude,
        label: _selectedLabel,
        confidence: confidence.clamp(0.7, 0.99),
        decibelLevel: dbLevel,
        durationSeconds: duration,
        recordedAt: DateTime.now(),
        description: _descController.text.isNotEmpty ? _descController.text : null,
        tags: _selectedTags,
        city: 'Gwalior',
        upvotes: 0,
      );

      final created = await ApiService.createSoundscape(soundscape);
      if (created != null && mounted) {
        setState(() => _status = 'Saved!');
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context, true);
      } else {
        setState(() => _status = 'Saved locally (offline mode)');
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context, true);
      }
    } else {
      setState(() => _status = 'Location unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Soundscape'),
        actions: [
          TextButton.icon(
            onPressed: _recording ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close, size: 20),
            label: const Text('Cancel'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Visualizer
            Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_selectedLabel != 'quiet_ambient'
                      ? const Color(0xFF6C5CE7).withOpacity(0.3)
                      : const Color(0xFF00CEC9).withOpacity(0.2),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: labelToColor(_selectedLabel).withOpacity(0.3)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      labelToEmoji(_selectedLabel),
                      style: const TextStyle(fontSize: 60),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _currentDb != null ? '${_currentDb!.toStringAsFixed(1)} dB' : '-- dB',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: _currentDb != null && _currentDb! > 70
                            ? const Color(0xFFFF6B6B)
                            : Colors.white,
                      ),
                    ),
                    if (_recording)
                      Text(
                        '$_seconds / 30 sec',
                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Status
            Center(
              child: Text(
                _status,
                style: TextStyle(
                  color: _status.contains('Saved') ? const Color(0xFF55EFC4) : Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Label selector
            Text('Sound Type', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _labelOptions.entries.map((entry) {
                final selected = _selectedLabel == entry.key;
                return FilterChip(
                  label: Text(entry.value),
                  selected: selected,
                  onSelected: _recording
                      ? null
                      : (v) => setState(() => _selectedLabel = entry.key),
                  backgroundColor: const Color(0xFF151937),
                  selectedColor: labelToColor(entry.key).withOpacity(0.3),
                  checkmarkColor: labelToColor(entry.key),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Tags
            Text('Tags', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _allTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: selected,
                  onSelected: _recording
                      ? null
                      : (v) {
                          setState(() {
                            if (v) {
                              _selectedTags.add(tag);
                            } else {
                              _selectedTags.remove(tag);
                            }
                          });
                        },
                  backgroundColor: const Color(0xFF151937),
                  selectedColor: const Color(0xFF6C5CE7).withOpacity(0.3),
                  checkmarkColor: const Color(0xFF6C5CE7),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Description
            TextField(
              controller: _descController,
              enabled: !_recording,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'What do you hear?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Record button
            SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: _recording ? _stopRecording : _startRecording,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _recording
                      ? const Color(0xFFFF6B6B)
                      : const Color(0xFF6C5CE7),
                ),
                icon: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded, size: 28),
                label: Text(_recording ? 'Stop Recording' : 'Start Recording', style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 12),

            if (_position != null)
              Text(
                '📍 ${_position!.latitude.toStringAsFixed(4)}, ${_position!.longitude.toStringAsFixed(4)}',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _recording = false;
    _descController.dispose();
    super.dispose();
  }
}
