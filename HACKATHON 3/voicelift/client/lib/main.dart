import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'core/di/injection.dart';
import 'features/scan/presentation/bloc/scan_bloc.dart';
import 'features/scan/presentation/pages/scan_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'history/presentation/pages/history_page.dart';
import 'settings/presentation/pages/settings_page.dart';
import 'onboarding/presentation/pages/onboarding_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark),
  );
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(VoiceLiftApp(prefs: prefs));
}

class VoiceLiftApp extends StatelessWidget {
  final SharedPreferences prefs;
  const VoiceLiftApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ScanBloc>(
      future: AppDI.getScanBloc(prefs),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SplashScreen();
        }
        final scanBloc = snapshot.data;
        if (scanBloc == null) return const _SplashScreen();
        return MultiBlocProvider(
          providers: [BlocProvider<ScanBloc>.value(value: scanBloc)],
          child: MaterialApp(
            title: 'VoiceLift',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            home: FutureBuilder<bool>(
              future: Future.value(prefs.getBool('onboarding_complete') ?? false),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const _SplashScreen();
                if (snapshot.data == true) return const _MainScreen();
                return OnboardingPage(prefs: prefs);
              },
            ),
          ),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: Icon(Icons.visibility_off_rounded, size: 60, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              const Text('VoiceLift', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.white)),
              const SizedBox(height: 8), const Text('See the world through sound', style: TextStyle(fontSize: 16, color: AppColors.grey400)),
              const SizedBox(height: 48), const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainScreen extends StatefulWidget {
  const _MainScreen();
  @override
  State<_MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<_MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = const [HomePage(), ScanPage(), HistoryPage(), SettingsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt_outlined), activeIcon: Icon(Icons.camera_alt), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.history_outlined), activeIcon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
