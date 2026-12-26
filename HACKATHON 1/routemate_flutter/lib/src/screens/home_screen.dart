import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:routemate_flutter/src/providers/auth_provider.dart';
import 'package:routemate_flutter/src/providers/route_provider.dart';
import 'package:routemate_flutter/src/screens/routes_screen.dart';
import 'package:routemate_flutter/src/screens/matches_screen.dart';
import 'package:routemate_flutter/src/screens/profile_screen.dart';
import 'package:routemate_flutter/src/widgets/bottom_nav.dart';
import 'package:routemate_flutter/src/widgets/carbon_impact_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RouteProvider>().loadRoutes();
      context.read<RouteProvider>().loadMatches();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    final pages = [
      _HomeContent(user: user),
      const RoutesScreen(),
      const MatchesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('RouteMate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications')),
              );
            },
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final Map<String, dynamic>? user;

  const _HomeContent({this.user});

  @override
  Widget build(BuildContext context) {
    final routeProvider = context.watch<RouteProvider>();

    return RefreshIndicator(
      onRefresh: () async {
        await routeProvider.loadRoutes();
        await routeProvider.loadMatches();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Welcome card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
                    child: Text(
                      (user?['name'] as String?)?.substring(0, 1).toUpperCase() ?? 'U',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${user?['name'] ?? 'User'}!',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Ready to share your commute today?',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Stats row
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.route_rounded,
                  label: 'Routes',
                  value: routeProvider.routes.length.toString(),
                  color: const Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.handshake_rounded,
                  label: 'Matches',
                  value: routeProvider.matches.length.toString(),
                  color: const Color(0xFF388E3C),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.eco_rounded,
                  label: 'CO₂ Saved',
                  value: '${routeProvider.carbonSaved.toStringAsFixed(1)} kg',
                  color: const Color(0xFF43A047),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Carbon impact visualization
          CarbonImpactCard(
            carbonSavedKg: routeProvider.carbonSaved,
            distanceKm: routeProvider.routes.fold<double>(0, (sum, r) => sum + ((r['actual_distance'] as double?) ?? 0.0)),
          ),
          const SizedBox(height: 20),

          // Quick actions
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  icon: Icons.add_road,
                  label: 'Add Route',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RoutesScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  icon: Icons.search_rounded,
                  label: 'Find Matches',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MatchesScreen()),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Recent routes
          if (routeProvider.routes.isNotEmpty) ...[
            const Text(
              'Your Routes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...routeProvider.routes.take(3).map((route) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2E7D32),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Icon(Icons.directions_rounded, color: Colors.white),
                ),
                title: Text(route['name'] ?? 'Unnamed Route'),
                subtitle: Text(
                  '${route['start_address'] ?? 'Start'} → ${route['end_address'] ?? 'End'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            )),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(icon, size: 32, color: const Color(0xFF2E7D32)),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
