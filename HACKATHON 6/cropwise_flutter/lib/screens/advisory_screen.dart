import 'package:flutter/material.dart';
import 'package:cropwise_flutter/models/crop.dart';
import 'package:cropwise_flutter/services/api_client.dart';

class AdvisoryScreen extends StatefulWidget {
  const AdvisoryScreen({super.key});

  @override
  State<AdvisoryScreen> createState() => _AdvisoryScreenState();
}

class _AdvisoryScreenState extends State<AdvisoryScreen> {
  final ApiClient _api = ApiClient();
  final _seasonController = TextEditingController(text: 'Rabi');
  final _waterController = TextEditingController(text: '500');
  final _minTempController = TextEditingController(text: '10');
  final _maxTempController = TextEditingController(text: '25');
  List<Crop>? _results;
  bool _loading = false;
  String? _error;

  Future<void> _getRecommendations() async {
    final season = _seasonController.text.trim();
    final water = int.tryParse(_waterController.text) ?? 0;
    final minT = int.tryParse(_minTempController.text) ?? 0;
    final maxT = int.tryParse(_maxTempController.text) ?? 0;
    if (season.isEmpty || water <= 0) return;

    setState(() { _loading = true; _error = null; _results = null; });
    try {
      final recs = await _api.recommendCrops(season: season, availableWaterMm: water, avgMinTempC: minT, avgMaxTempC: maxT);
      setState(() => _results = recs);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crop Advisory'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _seasonController,
                      decoration: const InputDecoration(labelText: 'Season (Rabi / Kharif)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _waterController,
                      decoration: const InputDecoration(labelText: 'Available Water (mm)', border: OutlineInputBorder(), hintText: 'e.g., 500'),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: TextField(
                          controller: _minTempController,
                          decoration: const InputDecoration(labelText: 'Min Temp (°C)', border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: TextField(
                          controller: _maxTempController,
                          decoration: const InputDecoration(labelText: 'Max Temp (°C)', border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                        )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _getRecommendations,
                        icon: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.search),
                        label: Text(_loading ? 'Analyzing...' : 'Get Recommendations'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Card(color: Colors.red[50], child: Padding(padding: const EdgeInsets.all(12), child: Text('Error: $_error'))),
            ],
            if (_results != null) ...[
              const SizedBox(height: 16),
              Text('Recommended Crops (${_results!.length})', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (_results!.isEmpty)
                Card(child: Padding(padding: const EdgeInsets.all(20), child: Text('No crops match your conditions. Try adjusting parameters.', style: TextStyle(color: Colors.grey[700]))))
              else
                ..._results!.map((crop) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: const Color(0xFFE8F5E9), child: Text(crop.name[0])),
                    title: Text(crop.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${crop.category} · ${crop.season} · ${crop.minWaterRequirementMm} mm water'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [Text('₹${crop.avgMarketPricePerQuintal}/qtl', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))), Text('${crop.avgYieldQuintalPerAcre} q/acre', style: TextStyle(fontSize: 11, color: Colors.grey[600]))],
                    ),
                  ),
                )),
            ],
          ],
        ),
      ),
    );
  }
}
