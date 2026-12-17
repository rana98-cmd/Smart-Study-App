import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/local_storage_service.dart';
import 'onboarding_screen.dart';
import 'main_screen.dart';
import '../utils/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2));

    try {
      // Firebase keeps the login session saved on the device,
      // so this also works offline for a logged-in student.
      final user = await FirebaseAuth.instance.authStateChanges().first;

      if (!mounted) return;

      if (user != null && user.emailVerified) {
        // Valid, verified session: open the dashboard.
        // HomeScreen loads the profile from local storage.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MainScreen(),
          ),
        );
        return;
      }

      // No valid session: the student must log in again.
      // Clear any old local profile so it cannot be used to skip login.
      await LocalStorageService.clearUser();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    } catch (e) {
      // Firebase could not be read: fall back to the saved local profile.
      final hasLocalProfile = await LocalStorageService.isUserSaved();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => hasLocalProfile
              ? const MainScreen()
              : const OnboardingScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App ka logo (assets/icon/icon.png, pubspec.yaml mein laga hua)
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/icon/icon.png',
                width: 120,
                height: 120,
                // Agar image na mile to purana icon dikha do, app crash na ho
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.timer,
                  size: 100,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Smart Study',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Plan smart. Stay focused.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
