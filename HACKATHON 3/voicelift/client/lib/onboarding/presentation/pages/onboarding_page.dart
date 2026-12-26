import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/constants/app_constants.dart';

class OnboardingPage extends StatefulWidget {
  final SharedPreferences prefs;
  const OnboardingPage({super.key, required this.prefs});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingSlide> _slides = [
    OnboardingSlide(
      icon: Icons.visibility_off_rounded,
      title: 'Welcome to VoiceLift',
      description: 'An accessibility tool that helps visually impaired users read printed text using their camera.',
      color: AppColors.primary,
    ),
    OnboardingSlide(
      icon: Icons.camera_alt_rounded,
      title: 'Point & Scan',
      description: 'Simply point your camera at any printed text, document, sign, or notice to instantly extract and hear it read aloud.',
      color: AppColors.secondary,
    ),
    OnboardingSlide(
      icon: Icons.volume_up_rounded,
      title: 'Listen Instantly',
      description: 'Natural text-to-speech reads the extracted text aloud in your preferred language and voice settings.',
      color: AppColors.accent,
    ),
    OnboardingSlide(
      icon: Icons.history_rounded,
      title: 'Save & Review',
      description: 'Keep track of important scans in your history. Access them anytime, anywhere.',
      color: AppColors.info,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _slides.length,
                itemBuilder: (context, index) => _OnboardingSlideContent(slide: _slides[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? AppColors.primary : AppColors.grey300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_currentPage == _slides.length - 1) {
                          await widget.prefs.setBool(AppConstants.keyOnboardingComplete, true);
                          if (mounted) {
                            Navigator.of(context).pushReplacementNamed('/main');
                          }
                        } else {
                          _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                        }
                      },
                      child: Text(_currentPage == _slides.length - 1 ? 'Get Started' : 'Next'),
                    ),
                  ),
                  if (_currentPage > 0)
                    TextButton(onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut), child: const Text('Back')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideContent extends StatelessWidget {
  final OnboardingSlide slide;
  const _OnboardingSlideContent({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: slide.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(slide.icon, size: 64, color: slide.color),
          ),
          const SizedBox(height: 48),
          Text(slide.title, style: AppTextStyles.headlineLarge, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(slide.description, style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class OnboardingSlide {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  OnboardingSlide({required this.icon, required this.title, required this.description, required this.color});
}
