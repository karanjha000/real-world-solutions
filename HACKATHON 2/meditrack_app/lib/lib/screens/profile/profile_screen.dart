import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
              ),
            ),
            accountName: Text(authProvider.userName ?? 'User'),
            accountEmail: Text(authProvider.userEmail ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (authProvider.userName ?? 'U')[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 32,
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outlined),
            title: const Text('Account Info'),
            subtitle: Text(authProvider.userEmail ?? 'Not signed in'),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.medication_rounded, color: Theme.of(context).colorScheme.primary),
            title: const Text('MediTrack AI'),
            subtitle: const Text('Version 1.0.0'),
          ),
          ListTile(
            leading: Icon(Icons.info_outline_rounded, color: Theme.of(context).colorScheme.primary),
            title: const Text('About'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'MediTrack AI',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.medication_rounded, size: 48),
                children: [
                  const Text(
                    'MediTrack AI uses on-device AI (Google ML Kit) to scan prescriptions '
                    'and automatically detect medications, dosages, and frequencies. '
                    'Built with Flutter and Serverpod for Hackathon 2.0.',
                  ),
                ],
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.privacy_tip_rounded, color: Colors.green.shade600),
            title: const Text('Privacy Policy'),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Privacy Policy'),
                  content: const SingleChildScrollView(
                    child: Text(
                      'MediTrack AI respects your privacy. Prescription scanning runs entirely '
                      'on your device using Google ML Kit. No prescription images are sent to '
                      'any server. Medication data is stored securely on your Serverpod backend '
                      'and used only to provide you with adherence tracking and insights. '
                      'We never share your health data with third parties.',
                    ),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                  ],
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout_rounded, color: Colors.red.shade400),
            title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sign Out?'),
                  content: const Text('Are you sure you want to sign out?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign Out')),
                  ],
                ),
              );
              if (confirmed == true) {
                await context.read<AuthProvider>().logout();
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
