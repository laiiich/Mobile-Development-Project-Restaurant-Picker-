import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'providers/filter_provider.dart';
import 'l10n/app_localizations.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/result_screen.dart';
import 'screens/recent_picks_screen.dart';
import 'screens/map_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/collections_screen.dart';
import 'screens/collection_detail_screen.dart';
import 'screens/visit_history_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/comparison_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'services/data_loader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Force reload to use new CSV (remove this line after first run)
  await DataLoader.forceReloadData();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FilterProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'What should I eat',
      locale: themeProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('zh', 'TW'),
        Locale('zh', 'CN'),
      ],
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (c) => const SplashScreen(),
        OnboardingScreen.routeName: (c) => const OnboardingScreen(),
        AuthScreen.routeName: (c) => const AuthScreen(),
        HomeScreen.routeName: (c) => const HomeScreen(),
        ResultScreen.routeName: (c) => const ResultScreen(),
        RecentPicksScreen.routeName: (c) => const RecentPicksScreen(),
        MapScreen.routeName: (c) => const MapScreen(),
        FavoritesScreen.routeName: (c) => const FavoritesScreen(),
        ProfileScreen.routeName: (c) => const ProfileScreen(),
        SettingsScreen.routeName: (c) => const SettingsScreen(),
        CollectionsScreen.routeName: (c) => const CollectionsScreen(),
        CollectionDetailScreen.routeName: (c) => const CollectionDetailScreen(),
        VisitHistoryScreen.routeName: (c) => const VisitHistoryScreen(),
        StatisticsScreen.routeName: (c) => const StatisticsScreen(),
        ComparisonScreen.routeName: (c) => const ComparisonScreen(),
        LoginScreen.routeName: (c) => const LoginScreen(),
        SignupScreen.routeName: (c) => const SignupScreen(),
      },
    );
  }
}
