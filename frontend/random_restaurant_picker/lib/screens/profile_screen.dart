import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme_provider.dart';
import '../l10n/l10n_extensions.dart';
import '../services/auth_service.dart';
import '../services/data_sync_service.dart';
import '../services/database_helper.dart';
import '../services/data_loader.dart';
import 'home_screen.dart';
import 'recent_picks_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  static const routeName = '/profile';
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 3; // Profile tab is selected (0=Home, 1=Recent, 2=Favorites, 3=Profile)
  bool _isSyncing = false;
  int _totalPicks = 0;
  int _totalFavorites = 0;
  int _totalVisited = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final picks = await DatabaseHelper.instance.getRecentPicks();
      final favorites = await DatabaseHelper.instance.getFavorites();
      final visits = await DatabaseHelper.instance.getAllVisits();

      if (mounted) {
        setState(() {
          _totalPicks = picks.length;
          _totalFavorites = favorites.length;
          _totalVisited = visits.length;
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  String _getLanguageLabel(Locale locale) {
    if (locale.languageCode == 'zh') {
      if (locale.countryCode == 'TW' || locale.countryCode == 'HK') {
        return '繁體中文';
      } else {
        return '简体中文';
      }
    }
    return 'English';
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;
    
    setState(() => _selectedIndex = index);
    
    // Navigate to the corresponding screen
    if (index == 0) {
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
    } else if (index == 1) {
      Navigator.of(context).pushReplacementNamed(RecentPicksScreen.routeName);
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed(FavoritesScreen.routeName);
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await AuthService.instance.logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          LoginScreen.routeName,
          (route) => false,
        );
      }
    }
  }

  Future<void> _reloadRestaurantData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reload Restaurant Data'),
        content: const Text(
          'This will clear the current database and reload all restaurant data with the latest geocoded coordinates.\n\n'
          'This is needed to enable the "Get Directions" feature.\n\n'
          'Do you want to continue?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reload'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: const AlertDialog(
          title: Text('Reloading Data'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Clearing database and reloading restaurants...'),
            ],
          ),
        ),
      ),
    );

    try {
      // Force reload from CSV with geocoded data
      await DataLoader.forceReloadData();
      
      if (mounted) {
        Navigator.pop(context); // Close progress dialog
        
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Success'),
            content: const Text('Restaurant data reloaded successfully!\n\nAll restaurants now have GPS coordinates and "Get Directions" will work.'),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Optionally restart the app or navigate to home
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close progress dialog
        
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text('Failed to reload data: $e'),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _showFAQ() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Frequently Asked Questions'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _faqItem(
                'How do I pick a random restaurant?',
                'Go to the Home screen, apply any filters you want, and tap the "Pick for Me" button.',
              ),
              const Divider(),
              _faqItem(
                'How do I save my favorite restaurants?',
                'Tap the heart icon on any restaurant card to add it to your favorites.',
              ),
              const Divider(),
              _faqItem(
                'What are collections?',
                'Collections let you organize restaurants into groups like "Date Night" or "Budget Eats". Create them from the Collections tab.',
              ),
              const Divider(),
              _faqItem(
                'How does the sync feature work?',
                'Sync uploads your favorites, collections, and visit history to the cloud. You can access them on any device after logging in.',
              ),
              const Divider(),
              _faqItem(
                'Can I filter restaurants by location?',
                'Yes! Use the "Near Me" filter to see restaurants sorted by distance from your current location.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _faqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  void _showBugReportForm() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report a Bug'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Bug Title',
                  hintText: 'Short description of the issue',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Please describe the bug in detail',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 8),
              Text(
                'Thank you for helping us improve!',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bug report submitted. Thank you!'),
                    backgroundColor: Colors.green,
                  ),
                );
                // In production, this would send the report to your backend
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a title')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings() {
    bool pushEnabled = true;
    bool emailEnabled = false;
    bool smsEnabled = false;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Notification Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Push Notifications'),
                subtitle: const Text('Get instant updates'),
                value: pushEnabled,
                onChanged: (value) => setState(() => pushEnabled = value),
              ),
              SwitchListTile(
                title: const Text('Email Notifications'),
                subtitle: const Text('Weekly digest'),
                value: emailEnabled,
                onChanged: (value) => setState(() => emailEnabled = value),
              ),
              SwitchListTile(
                title: const Text('SMS Notifications'),
                subtitle: const Text('Important updates only'),
                value: smsEnabled,
                onChanged: (value) => setState(() => smsEnabled = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notification settings saved'),
                    backgroundColor: Colors.green,
                  ),
                );
                // In production, save to backend/preferences
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSync() async {
    if (_isSyncing) return;

    setState(() => _isSyncing = true);

    try {
      final result = await DataSyncService.instance.manualSync();
      if (mounted) {
        // Reload stats after sync
        if (result.success) {
          await _loadStats();
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: result.success ? Colors.green : Colors.red,
            duration: const Duration(seconds: 4),
            action: !result.success && (result.message.contains('login') || result.message.contains('expired'))
                ? SnackBarAction(
                    label: 'Login',
                    textColor: Colors.white,
                    onPressed: () {
                      Navigator.of(context).pushNamed(LoginScreen.routeName);
                    },
                  )
                : null,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return context.t('just_now');
    } else if (difference.inHours < 1) {
      return context.t('minutes_ago').replaceAll('{0}', '${difference.inMinutes}');
    } else if (difference.inDays < 1) {
      return context.t('hours_ago').replaceAll('{0}', '${difference.inHours}');
    } else if (difference.inDays < 7) {
      return context.t('days_ago').replaceAll('{0}', '${difference.inDays}');
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  Future<void> _showEditProfileDialog() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;

    final emailController = TextEditingController(text: user.email);
    final usernameController = TextEditingController(text: user.username);
    final fullNameController = TextEditingController(text: user.fullName ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter username';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: fullNameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name (Optional)',
                    prefixIcon: Icon(Icons.badge),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        await AuthService.instance.updateProfile(
          email: emailController.text != user.email ? emailController.text : null,
          username: usernameController.text != user.username ? usernameController.text : null,
          fullName: fullNameController.text != user.fullName ? fullNameController.text : null,
        );

        if (mounted) {
          setState(() {}); // Refresh UI
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update profile: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }

    emailController.dispose();
    usernameController.dispose();
    fullNameController.dispose();
  }

  Future<void> _showChangePasswordDialog() async {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool obscureCurrentPassword = true;
    bool obscureNewPassword = true;
    bool obscureConfirmPassword = true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Change Password'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentPasswordController,
                    decoration: InputDecoration(
                      labelText: 'Current Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureCurrentPassword ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() => obscureCurrentPassword = !obscureCurrentPassword);
                        },
                      ),
                    ),
                    obscureText: obscureCurrentPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter current password';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: newPasswordController,
                    decoration: InputDecoration(
                      labelText: 'New Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() => obscureNewPassword = !obscureNewPassword);
                        },
                      ),
                    ),
                    obscureText: obscureNewPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter new password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: confirmPasswordController,
                    decoration: InputDecoration(
                      labelText: 'Confirm New Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() => obscureConfirmPassword = !obscureConfirmPassword);
                        },
                      ),
                    ),
                    obscureText: obscureConfirmPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm password';
                      }
                      if (value != newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Change Password'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      try {
        await AuthService.instance.changePassword(
          currentPassword: currentPasswordController.text,
          newPassword: newPasswordController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password changed successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to change password: ${e.toString().replaceAll('ApiException: Failed to change password: ', '')}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }

    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
  }

  void _showPrivacyPolicyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Last updated: November 13, 2025',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '1. Information We Collect',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'We collect information you provide directly, such as your email, username, and preferences for restaurant recommendations.',
              ),
              const SizedBox(height: 16),
              const Text(
                '2. How We Use Your Information',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your data is used to personalize your experience, save your favorites, and sync your preferences across devices.',
              ),
              const SizedBox(height: 16),
              const Text(
                '3. Data Security',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'We implement security measures to protect your personal information. All passwords are hashed and data transmissions are encrypted.',
              ),
              const SizedBox(height: 16),
              const Text(
                '4. Your Rights',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'You have the right to access, update, or delete your personal data at any time through your profile settings.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpSupportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.email, color: Colors.blue),
                title: const Text('Email Support'),
                subtitle: const Text('xxx@xxx.com'),
                onTap: () {
                  // In real app, would open email client
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Email client would open here')),
                  );
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.help_outline, color: Colors.green),
                title: const Text('FAQ'),
                subtitle: const Text('Frequently asked questions'),
                onTap: () {
                  Navigator.pop(context);
                  _showFAQ();
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.bug_report, color: Colors.orange),
                title: const Text('Report a Bug'),
                subtitle: const Text('Help us improve the app'),
                onTap: () {
                  Navigator.pop(context);
                  _showBugReportForm();
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.star, color: Colors.amber),
                title: const Text('Rate Us'),
                subtitle: const Text('Share your feedback'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('App store link would open here')),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final selectedLanguage = _getLanguageLabel(themeProvider.locale);
    final user = AuthService.instance.currentUser;
    final isLoggedIn = AuthService.instance.isLoggedIn;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('profile')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).pushNamed(SettingsScreen.routeName);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer,
                    Theme.of(context).colorScheme.surface,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          isLoggedIn && user != null
                              ? user.username.substring(0, 1).toUpperCase()
                              : 'G',
                          style: const TextStyle(
                            fontSize: 48,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isLoggedIn)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.green,
                            child: const Icon(Icons.check, size: 16, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isLoggedIn && user != null
                        ? (user.fullName ?? user.username)
                        : context.t('guest_user'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isLoggedIn && user != null
                        ? user.email
                        : 'Not logged in',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  if (!isLoggedIn) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushNamed(LoginScreen.routeName);
                      },
                      icon: const Icon(Icons.login),
                      label: const Text('Login'),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatCard(context, _isLoadingStats ? '-' : '$_totalPicks', context.t('picks')),
                      _buildStatCard(context, _isLoadingStats ? '-' : '$_totalFavorites', context.t('nav_favorites')),
                      _buildStatCard(context, _isLoadingStats ? '-' : '$_totalVisited', context.t('visited')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            
            // Sync Section (only if logged in)
            if (isLoggedIn) ...[
              _buildSectionTitle(context, context.t('data_sync')),
              ListTile(
                leading: const Icon(Icons.sync),
                title: Text(context.t('sync_data')),
                subtitle: Text(
                  DataSyncService.instance.lastSyncTime != null
                      ? context.t('last_synced').replaceAll('{0}', _formatDateTime(DataSyncService.instance.lastSyncTime!))
                      : context.t('not_synced_yet'),
                ),
                trailing: _isSyncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: _isSyncing ? null : _handleSync,
              ),
              const Divider(height: 24),
            ],
            
            // Account Section
            _buildSectionTitle(context, context.t('account')),
            if (isLoggedIn) ...[
              _buildListTile(
                context,
                Icons.person_outline,
                context.t('edit_profile'),
                context.t('update_profile'),
                _showEditProfileDialog,
              ),
              _buildListTile(
                context,
                Icons.lock_outline,
                context.t('change_password'),
                context.t('update_password'),
                _showChangePasswordDialog,
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Login'),
                subtitle: const Text('Access your account'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).pushNamed(LoginScreen.routeName);
                },
              ),
            ],
            
            const Divider(height: 24),
            
            // Preferences Section
            _buildSectionTitle(context, context.t('preferences')),
            _buildListTile(
              context,
              Icons.language,
              context.t('language'),
              selectedLanguage,
              () {
                _showLanguageDialog();
              },
            ),
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: Text(context.t('dark_mode')),
                  subtitle: Text(themeProvider.isDarkMode ? context.t('enabled') : context.t('disabled')),
                  value: themeProvider.isDarkMode,
                  onChanged: (value) {
                    themeProvider.toggleDarkMode();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(value ? context.t('dark_mode_enabled') : context.t('dark_mode_disabled')),
                      ),
                    );
                  },
                );
              },
            ),
            _buildListTile(
              context,
              Icons.palette_outlined,
              context.t('theme_color'),
              context.t('choose_color'),
              () {
                _showThemeColorDialog();
              },
            ),
            _buildListTile(
              context,
              Icons.notifications_outlined,
              context.t('notifications'),
              context.t('manage_notifications'),
              () {
                _showNotificationSettings();
              },
            ),
            
            const Divider(height: 24),
            
            // Activity Section
            _buildSectionTitle(context, context.t('activity')),
            _buildListTile(
              context,
              Icons.history,
              context.t('visit_history'),
              context.t('view_visit_history'),
              () {
                Navigator.of(context).pushNamed('/visit-history');
              },
            ),
            _buildListTile(
              context,
              Icons.bar_chart,
              context.t('dining_statistics'),
              context.t('see_dining_insights'),
              () {
                Navigator.of(context).pushNamed('/statistics');
              },
            ),
            
            const Divider(height: 24),
            
            // About Section
            _buildSectionTitle(context, context.t('about')),
            _buildListTile(
              context,
              Icons.info_outline,
              context.t('about_app'),
              context.t('version'),
              () {
                _showAboutDialog();
              },
            ),
            _buildListTile(
              context,
              Icons.privacy_tip_outlined,
              context.t('privacy_policy'),
              context.t('read_privacy'),
              _showPrivacyPolicyDialog,
            ),
            _buildListTile(
              context,
              Icons.help_outline,
              context.t('help_support'),
              context.t('get_help'),
              _showHelpSupportDialog,
            ),
            _buildListTile(
              context,
              Icons.refresh,
              'Reload Restaurant Data',
              'Clear and reload database with latest data',
              _reloadRestaurantData,
            ),
            
            const Divider(height: 24),
            
            // Logout Button (only if logged in)
            if (isLoggedIn) ...[
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _handleLogout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      side: BorderSide(color: Theme.of(context).colorScheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: context.t('nav_home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            activeIcon: const Icon(Icons.history),
            label: context.t('nav_recent'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border),
            activeIcon: const Icon(Icons.favorite),
            label: context.t('nav_favorites'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: context.t('nav_profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String count, String label) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            Text(
              count,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showLanguageDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    String currentLanguage = _getLanguageLabel(themeProvider.locale);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('select_language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: 'English',
              groupValue: currentLanguage,
              onChanged: (value) {
                themeProvider.setLocale(const Locale('en'));
                Navigator.of(ctx).pop();
              },
            ),
            RadioListTile<String>(
              title: const Text('繁體中文'),
              value: '繁體中文',
              groupValue: currentLanguage,
              onChanged: (value) {
                themeProvider.setLocale(const Locale('zh', 'TW'));
                Navigator.of(ctx).pop();
              },
            ),
            RadioListTile<String>(
              title: const Text('简体中文'),
              value: '简体中文',
              groupValue: currentLanguage,
              onChanged: (value) {
                themeProvider.setLocale(const Locale('zh', 'CN'));
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showThemeColorDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Choose Theme Color'),
        content: SingleChildScrollView(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildColorOption(ctx, Colors.deepOrange, 'Orange', themeProvider),
              _buildColorOption(ctx, Colors.blue, 'Blue', themeProvider),
              _buildColorOption(ctx, Colors.green, 'Green', themeProvider),
              _buildColorOption(ctx, Colors.purple, 'Purple', themeProvider),
              _buildColorOption(ctx, Colors.red, 'Red', themeProvider),
              _buildColorOption(ctx, Colors.teal, 'Teal', themeProvider),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildColorOption(BuildContext ctx, Color color, String name, ThemeProvider provider) {
    return InkWell(
      onTap: () {
        provider.setThemeColor(color);
        Navigator.of(ctx).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Theme color changed to $name')),
        );
      },
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300, width: 2),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('About'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('app_name'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Version: 1.0.0'),
            const SizedBox(height: 16),
            const Text('Discover new dining experiences in Hong Kong with our smart restaurant picker!'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
