import 'package:flutter/material.dart';
import '../l10n/l10n_extensions.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatelessWidget {
  static const routeName = '/onboarding';
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                children: [
                  _buildSlide(context, context.t('onboarding_title1'), context.t('onboarding_subtitle1'), 1),
                  _buildSlide(context, context.t('onboarding_title2'), context.t('onboarding_subtitle2'), 2),
                  _buildSlide(context, context.t('onboarding_title3'), context.t('onboarding_subtitle3'), 3),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => Navigator.of(context).pushReplacementNamed(AuthScreen.routeName),
                child: Text(context.t('get_started')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(BuildContext context, String title, String subtitle, int slideNumber) {
    // Map slide numbers to icons
    IconData icon;
    Color iconColor;
    switch (slideNumber) {
      case 1:
        icon = Icons.tune;
        iconColor = Colors.orange;
        break;
      case 2:
        icon = Icons.casino;
        iconColor = Colors.purple;
        break;
      case 3:
        icon = Icons.navigation;
        iconColor = Colors.blue;
        break;
      default:
        icon = Icons.restaurant;
        iconColor = Colors.red;
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 220,
            child: Icon(
              icon,
              size: 180,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(subtitle, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
