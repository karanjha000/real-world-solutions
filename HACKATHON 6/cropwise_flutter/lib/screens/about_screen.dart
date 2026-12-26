import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About CropWise'), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.agriculture, size: 64, color: Color(0xFF2E7D32)),
                  const SizedBox(height: 12),
                  Text('CropWise', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Smart Crop Advisory & Market Intelligence', style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  _aboutRow('Version', '1.0.0'),
                  _aboutRow('Platform', 'Flutter + Serverpod'),
                  _aboutRow('Backend', 'Serverpod (Dart)'),
                  _aboutRow('Database', 'PostgreSQL'),
                  _aboutRow('Deployment', 'Serverpod Cloud'),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text('CropWise helps farmers make better decisions by combining crop intelligence with real-time mandi prices. Get personalized crop recommendations based on your local conditions and compare prices across markets to maximize profitability.',
                    style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.justify),
                  const SizedBox(height: 12),
                  Text('Note: This app uses reference datasets for demonstration. For production use, integrate live data from official agri-market APIs and weather services.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]), textAlign: TextAlign.justify),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: TextStyle(color: Colors.grey[700])), Text(value, style: const TextStyle(fontWeight: FontWeight.w500))],
      ),
    );
  }
}
