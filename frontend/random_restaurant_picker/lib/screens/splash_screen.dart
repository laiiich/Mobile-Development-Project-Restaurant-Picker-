import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/l10n_extensions.dart';
import '../services/auth_service.dart';
import '../services/data_sync_service.dart';
import 'onboarding_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = '/splash';
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Wait for splash animation
    await Future.delayed(const Duration(milliseconds: 2400));

    if (!mounted) return;

    // Check if user is authenticated
    try {
      final isAuthenticated = await AuthService.instance.checkAuthentication();

      if (!mounted) return;

      if (isAuthenticated) {
        // User is logged in - sync data in background
        DataSyncService.instance.autoSyncOnStart();
        // Navigate to home
        Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
      } else {
        // User not logged in - show login screen
        Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
      }
    } catch (e) {
      // Error checking auth - go to login
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.surface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                size: 80,
                color: Colors.deepOrange,
              ),
            ),
            const SizedBox(height: 20),
            Text(context.t('splash_title'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Opacity(
              opacity: 0.9,
              child: Text(context.t('splash_subtitle'), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }
}
