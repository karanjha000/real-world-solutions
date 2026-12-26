import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../widgets/helpers.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map<String, int> _distribution = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final dist = await ApiService.getLabelDistribution();
    setState(() {
      _distribution = dist;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soundscape Analytics'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C5CE7)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Sound Type Distribution', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 60,
                        sections: _distribution.entries.map((entry) {
                          final color = labelToColor(entry.key);
                          return PieChartSectionData(
                            color: color,
                            value: entry.value.toDouble(),
                            title: '${entry.value}',
                            titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                            radius: 100,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._distribution.entries.map((entry) {
                    final total = _distribution.values.fold(0, (a, b) => a + b);
                    final pct = total > 0 ? (entry.value / total * 100).toStringAsFixed(1) : '0.0';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Text(labelToEmoji(entry.key), style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(formatLabel(entry.key), style: const TextStyle(fontSize: 14))),
                          Text('${entry.value} ($pct%)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    );
                  }).toList(),
                  if (_distribution.isEmpty)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('No data yet. Start recording soundscapes!', textAlign: TextAlign.center),
                    )),
                ],
              ),
            ),
    );
  }
}
