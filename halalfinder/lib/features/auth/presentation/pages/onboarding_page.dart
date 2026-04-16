import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  final _pages = [
    _OnboardingData(
      icon: Icons.mosque,
      title: 'Find Halal Food',
      subtitle:
          'Discover trusted halal restaurants, cafes, and groceries in Dire Dawa, Addis Ababa, and Harar.',
      color: AppColors.primary,
    ),
    _OnboardingData(
      icon: Icons.verified_user,
      title: 'Verified & Trusted',
      subtitle:
          'Every restaurant is verified by admins and rated by the Muslim community for your peace of mind.',
      color: AppColors.primaryLight,
    ),
    _OnboardingData(
      icon: Icons.map,
      title: 'Map & Navigation',
      subtitle:
          'Find halal places near you on an interactive map with GPS navigation support.',
      color: AppColors.gold,
    ),
    _OnboardingData(
      icon: Icons.wifi_off,
      title: 'Works Offline',
      subtitle:
          'Save your favorite restaurants and access them even without internet — perfect for Ethiopia.',
      color: AppColors.primaryDark,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: _pages.length,
            itemBuilder: (context, i) => _OnboardingSlide(data: _pages[i]),
          ),
          // Dots
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _page == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _page == i
                        ? AppColors.primary
                        : AppColors.primary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          // Buttons
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Row(
              children: [
                if (_page > 0)
                  TextButton(
                    onPressed: () => _controller.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut),
                    child: const Text('Back',
                        style: TextStyle(
                            fontFamily: 'Cairo', color: AppColors.textSecondary)),
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () async {
                    if (_page < _pages.length - 1) {
                      _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut);
                    } else {
                      final prefs = sl<SharedPreferences>();
                      await prefs.setBool(AppConstants.onboardingDoneKey, true);
                      if (context.mounted) context.go('/login');
                    }
                  },
                  child: Text(_page < _pages.length - 1 ? 'Next' : 'Get Started'),
                ),
              ],
            ),
          ),
          // Skip
          if (_page < _pages.length - 1)
            Positioned(
              top: 50,
              right: 20,
              child: TextButton(
                onPressed: () async {
                  final prefs = sl<SharedPreferences>();
                  await prefs.setBool(AppConstants.onboardingDoneKey, true);
                  if (context.mounted) context.go('/login');
                },
                child: const Text('Skip',
                    style: TextStyle(
                        fontFamily: 'Cairo', color: AppColors.textSecondary)),
              ),
            ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  _OnboardingData(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.color});
}

class _OnboardingSlide extends StatelessWidget {
  final _OnboardingData data;
  const _OnboardingSlide({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [data.color.withOpacity(0.1), Colors.white],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: data.color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(data.icon, size: 72, color: data.color),
              ),
              const SizedBox(height: 48),
              Text(
                data.title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                data.subtitle,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
