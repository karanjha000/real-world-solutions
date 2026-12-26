import 'package:flutter/material.dart';
import 'package:cropwise_flutter/models/crop.dart';
import 'package:cropwise_flutter/services/api_client.dart';

class CropsScreen extends StatefulWidget {
  const CropsScreen({super.key});

  @override
  State<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends State<CropsScreen> with SingleTickerProviderStateMixin {
  final ApiClient _api = ApiClient();
  late Future<List<Crop>> _cropsFuture;
  int? _selectedCropId;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _cropsFuture = _api.listCrops();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshCrops() async {
    final season = _tabController.index == 0 ? null :
                   _tabController.index == 1 ? 'Rabi' : 'Kharif';
    setState(() {
      _cropsFuture = _api.listCrops(seasonFilter: season);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Encyclopedia'),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        bottom: TabBar(
          controller: _tabController,
          onTap: (_) => _refreshCrops(),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Rabi'),
            Tab(text: 'Kharif'),
          ],
        ),
      ),
      body: FutureBuilder<List<Crop>>(
        future: _cropsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final crops = snapshot.data ?? [];
          if (crops.isEmpty) return const Center(child: Text('No crops found.'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: crops.length,
            itemBuilder: (context, i) {
              final crop = crops[i];
              final isSelected = _selectedCropId == crop.id;
              return Card(
                elevation: isSelected ? 4 : 1,
                color: isSelected ? const Color(0xFFE8F5E9) : null,
                child: ListTile(
                  title: Text(crop.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${crop.category} · ${crop.season} · ₹${crop.avgMarketPricePerQuintal}/qtl'),
                  trailing: Icon(isSelected ? Icons.arrow_drop_up : Icons.arrow_forward_ios, size: 20),
                  onTap: () {
                    setState(() => _selectedCropId = crop.id);
                    _showCropDetail(context, crop);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCropDetail(BuildContext context, Crop crop) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.4,
        maxChildSize: 0.85,
        expand: false,
        builder: (ctx, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text(crop.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  Chip(label: Text(crop.category), backgroundColor: const Color(0xFFE8F5E9)),
                  Chip(label: Text(crop.season)),
                ]),
                const SizedBox(height: 16),
                _infoRow('Avg Yield', '${crop.avgYieldQuintalPerAcre} quintal/acre'),
                _infoRow('Market Price', '₹${crop.avgMarketPricePerQuintal}/quintal'),
                _infoRow('Water Need', '${crop.minWaterRequirementMm} mm'),
                _infoRow('Temp Range', '${crop.minTemperatureC}–${crop.maxTemperatureC}°C'),
                const SizedBox(height: 12),
                Text(crop.description, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
