import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/soundscape.dart';
import '../services/api_service.dart';
import 'record_screen.dart';
import 'detail_screen.dart';
import 'analytics_screen.dart';
import '../widgets/helpers.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<Soundscape> _soundscapes = [];
  bool _loading = true;
  LatLng? _userLocation;
  final MapController _mapController = MapController();

  Future<void> _requestPermissions() async {
    await Permission.location.request();
    await Permission.microphone.request();
    _getCurrentLocation();
    if (mounted) setState(() {});
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) {
        setState(() => _userLocation = LatLng(position.latitude, position.longitude));
      }
    } catch (e) {
      debugPrint('Location error: $e');
    }
  }

  Future<void> _loadSoundscapes() async {
    setState(() => _loading = true);
    final data = await ApiService.getSoundscapes();
    if (mounted) {
      setState(() {
        _soundscapes = data;
        _loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _requestPermissions();
    await _loadSoundscapes();
  }

  void _onMarkerTapped(Soundscape s) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailScreen(soundscape: s)),
    ).then((_) => _loadSoundscapes());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SonicCart', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadSoundscapes,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C5CE7)))
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _userLocation ?? const LatLng(26.2124, 78.1778),
                initialZoom: 14,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'app.soniccart.flutter',
                ),
                if (_userLocation != null)
                  MarkerLayer(markers: [
                    Marker(
                      point: _userLocation!,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFF6C5CE7).withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.my_location, color: Color(0xFF6C5CE7)),
                      ),
                    ),
                  ]),
                MarkerLayer(markers: _soundscapes.map((s) {
                  return Marker(
                    point: LatLng(s.latitude, s.longitude),
                    width: 50,
                    height: 50,
                    child: GestureDetector(
                      onTap: () => _onMarkerTapped(s),
                      child: Container(
                        decoration: BoxDecoration(
                          color: labelToColor(s.label),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: labelToColor(s.label).withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(child: Text(labelToEmoji(s.label), style: const TextStyle(fontSize: 22))),
                      ),
                    ),
                  );
                }).toList()),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RecordScreen()),
          );
          if (result == true && mounted) _loadSoundscapes();
        },
        backgroundColor: const Color(0xFF6C5CE7),
        icon: const Icon(Icons.mic_rounded),
        label: const Text('Record Soundscape'),
      ),
    );
  }
}
