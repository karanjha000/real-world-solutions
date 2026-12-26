import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cropwise_flutter/models/market_price.dart';
import 'package:cropwise_flutter/services/api_client.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final ApiClient _api = ApiClient();
  late Future<List<String>> _cropsFuture;
  String? _selectedCrop;
  List<MarketPrice>? _priceComparison;
  bool _comparing = false;

  @override
  void initState() {
    super.initState();
    _cropsFuture = _api.getAvailableCrops();
  }

  Future<void> _loadComparison(String crop) async {
    setState(() {
      _selectedCrop = crop;
      _comparing = true;
      _priceComparison = null;
    });
    try {
      final prices = await _api.compareCropPrices(crop);
      setState(() => _priceComparison = prices);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _comparing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Market Prices'), elevation: 0),
      body: Column(
        children: [
          FutureBuilder<List<String>>(
            future: _cropsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator());
              }
              if (snapshot.hasError) return Padding(padding: const EdgeInsets.all(16), child: Text('Error: ${snapshot.error}'));
              final crops = snapshot.data ?? [];
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: crops.map((c) {
                    final isSelected = _selectedCrop == c;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(c),
                        selected: isSelected,
                        onSelected: (_) => _loadComparison(c),
                        selectedColor: const Color(0xFF2E7D32),
                        labelStyle: TextStyle(color: isSelected ? Colors.white : null),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: _comparing
                ? const Center(child: CircularProgressIndicator())
                : _priceComparison == null
                    ? Center(child: Text('Select a crop above to compare mandi prices.', style: TextStyle(color: Colors.grey[600])))
                    : _buildComparisonView(_priceComparison!),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonView(List<MarketPrice> prices) {
    if (prices.isEmpty) return const Center(child: Text('No price data available.'));
    final modalPrices = prices.map((p) => p.modalPricePerQuintal.toDouble()).toList();
    final maxPrice = modalPrices.reduce((a, b) => a > b ? a : b);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_selectedCrop ?? '', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(height: 220, child: _priceBarChart(prices, modalPrices, maxPrice)),
          const SizedBox(height: 24),
          const Text('Price Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ...prices.map((p) => _priceCard(p)),
        ],
      ),
    );
  }

  Widget _priceBarChart(List<MarketPrice> prices, List<double> values, double maxPrice) {
    final barGroups = values.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [BarChartRodData(toY: entry.value, color: const Color(0xFF2E7D32), width: 24, borderRadius: BorderRadius.circular(4))],
      );
    }).toList();

    return BarChart(
      BarChartData(
        barGroups: barGroups,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i >= prices.length) return const SizedBox.shrink();
                final shortName = prices[i].mandiName.replaceAll(' Mandi', '').toUpperCase();
                return Padding(padding: const EdgeInsets.only(top: 4), child: Text(shortName, style: const TextStyle(fontSize: 9)));
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        maxY: maxPrice * 1.1,
      ),
    );
  }

  Widget _priceCard(MarketPrice p) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(p.mandiName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${p.district}, ${p.state} · ${p.arrivalDate}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('₹${p.modalPricePerQuintal}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2E7D32))),
            Text('₹${p.minPricePerQuintal}–${p.maxPricePerQuintal}', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
