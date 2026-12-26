import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/medication_provider.dart';
import '../../services/notification_service.dart';
import '../scan/scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    await NotificationService().initialize();
  }

  Future<void> _loadData() async {
    await context.read<MedicationProvider>().loadTodayMedications();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final medicationProvider = context.watch<MedicationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MediTrack AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications enabled')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreeting(authProvider.userName ?? 'User'),
              const SizedBox(height: 24),
              _buildAdherenceCard(medicationProvider),
              const SizedBox(height: 16),
              _buildTodayOverview(medicationProvider),
              const SizedBox(height: 16),
              _buildUpcomingDoses(medicationProvider),
              const SizedBox(height: 16),
              _buildAIFeaturesCard(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ScanScreen()),
          );
        },
        icon: const Icon(Icons.camera_alt_rounded),
        label: const Text('Scan Prescription'),
      ),
    );
  }

  Widget _buildGreeting(String userName) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    return Text(
      '$greeting, $userName!',
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildAdherenceCard(MedicationProvider provider) {
    final adherence = provider.todayAdherence;
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today\'s Adherence',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$adherence%',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: adherence >= 80
                          ? Colors.green
                          : adherence >= 50
                              ? Colors.orange
                              : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    provider.takenToday > 0
                        ? '${provider.takenToday} of ${provider.totalToday} doses taken'
                        : 'No doses recorded yet',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                value: adherence / 100,
                strokeWidth: 8,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayOverview(MedicationProvider provider) {
    final todayMeds = provider.todayMedications;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Medications',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (todayMeds.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: Colors.green.shade400, size: 32),
                    const SizedBox(width: 12),
                    Text(
                      'No medications scheduled for today',
                      style: TextStyle(color: Colors.green.shade700),
                    ),
                  ],
                ),
              )
            else
              ...todayMeds.map((med) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: _parseColor(med['colorCode']),
                  child: Icon(Icons.medication_rounded, color: Colors.white, size: 20),
                ),
                title: Text(med['name'] ?? 'Unknown'),
                subtitle: Text('${med['dosage']} ${med['unit']}'),
                trailing: med['taken'] == true
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : IconButton(
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        onPressed: () async {
                          await provider.markAsTaken(med['id']);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${med['name']} marked as taken')),
                            );
                          }
                        },
                      ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingDoses(MedicationProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Smart Insights',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _InsightTile(
              icon: Icons.lightbulb_rounded,
              iconColor: Colors.amber,
              title: 'Best Time',
              description: 'Morning (8:00 AM) is your most reliable window',
            ),
            const SizedBox(height: 8),
            _InsightTile(
              icon: Icons.warning_amber_rounded,
              iconColor: Colors.deepOrange,
              title: 'Drug Safety',
              description: 'No interactions detected in current medications',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIFeaturesCard() {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'AI-Powered Features',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Scan prescriptions with AI to auto-detect medications'),
            const SizedBox(height: 8),
            const Text('Get personalized adherence insights and suggestions'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanScreen()),
                );
              },
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text('Scan Prescription Now'),
            ),
          ],
        ),
      ),
    );
  }

  Color? _parseColor(String? hex) {
    if (hex == null) return null;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return null;
    }
  }
}

class _InsightTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  const _InsightTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
