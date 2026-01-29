import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme_provider.dart';
import '../l10n/l10n_extensions.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = '/settings';
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  bool _soundEnabled = true;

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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final selectedLanguage = _getLanguageLabel(themeProvider.locale);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('settings')),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Appearance Section
          _buildSectionHeader(context.t('appearance')),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return SwitchListTile(
                secondary: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                title: Text(context.t('dark_mode')),
                subtitle: Text(themeProvider.isDarkMode ? context.t('enabled') : context.t('disabled')),
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleDarkMode();
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(context.t('theme_color')),
            subtitle: Text(context.t('choose_color')),
            trailing: Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: themeProvider.themeColor,
                    shape: BoxShape.circle,
                  ),
                );
              },
            ),
            onTap: () {
              _showThemeColorDialog();
            },
          ),

          const Divider(height: 24),

          // Language & Region
          _buildSectionHeader(context.t('language_region')),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(context.t('language')),
            subtitle: Text(selectedLanguage),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showLanguageDialog();
            },
          ),

          const Divider(height: 24),

          // Notifications Section
          _buildSectionHeader(context.t('notifications')),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(context.t('push_notifications')),
            subtitle: Text(context.t('receive_notifications')),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up_outlined),
            title: Text(context.t('sound')),
            subtitle: Text(context.t('play_sound')),
            value: _soundEnabled,
            onChanged: (value) {
              setState(() {
                _soundEnabled = value;
              });
            },
          ),

          const Divider(height: 24),

          // Location Section
          _buildSectionHeader(context.t('location')),
          SwitchListTile(
            secondary: const Icon(Icons.location_on_outlined),
            title: Text(context.t('location_services')),
            subtitle: Text(context.t('allow_location')),
            value: _locationEnabled,
            onChanged: (value) {
              setState(() {
                _locationEnabled = value;
              });
            },
          ),

          const Divider(height: 24),

          // Privacy & Security
          _buildSectionHeader(context.t('privacy_security')),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(context.t('privacy_policy')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showPrivacyPolicyDialog();
            },
          ),
          ListTile(
            leading: const Icon(Icons.security_outlined),
            title: Text(context.t('terms_of_service')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showTermsDialog();
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(context.t('clear_cache')),
            subtitle: Text(context.t('free_storage')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showClearCacheDialog();
            },
          ),

          const Divider(height: 24),

          // About Section
          _buildSectionHeader(context.t('about')),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(context.t('about_app')),
            subtitle: Text(context.t('version')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showAboutDialog();
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: Text(context.t('help_support')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showHelpDialog();
            },
          ),
          ListTile(
            leading: const Icon(Icons.rate_review_outlined),
            title: Text(context.t('rate_app')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.t('thank_you'))),
              );
            },
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  void _showThemeColorDialog() {
    final List<Map<String, dynamic>> colors = [
      {'name': 'Orange', 'color': Colors.deepOrange},
      {'name': 'Pink', 'color': Colors.pink},
      {'name': 'Purple', 'color': Colors.purple},
      {'name': 'Teal', 'color': Colors.teal},
      {'name': 'Blue', 'color': Colors.blue},
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          context.t('theme_color'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        content: Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: colors.map((colorData) {
                    final isSelected = themeProvider.themeColor.value == colorData['color'].value;
                    
                    return GestureDetector(
                      onTap: () {
                        themeProvider.setThemeColor(colorData['color']);
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: colorData['color'],
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: colorData['color'],
                                  width: 3,
                                )
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: colorData['color'].withOpacity(0.4),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 24,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: Text(context.t('done')),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    
    // Determine current language from locale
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
      ),
    );
  }

  void _showPrivacyPolicyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('privacy_policy')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.t('privacy_intro'),
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Text(
                context.t('privacy_point1'),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                context.t('privacy_point2'),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                context.t('privacy_point3'),
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.t('close')),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('terms_of_service')),
        content: SingleChildScrollView(
          child: Text(
            context.t('terms_intro'),
            style: const TextStyle(fontSize: 14),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.t('close')),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('clear_cache_title')),
        content: Text(context.t('clear_cache_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.t('cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.t('cache_cleared'))),
              );
            },
            child: Text(context.t('clear')),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('about_app_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t('version'), style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(context.t('about_app_desc')),
            const SizedBox(height: 8),
            Text(context.t('about_app_tagline')),
            const SizedBox(height: 12),
            const Text('© 2025 What Should I Eat?', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.t('close')),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('help_support')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.t('help_how_to'), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(context.t('help_step1')),
              const SizedBox(height: 6),
              Text(context.t('help_step2')),
              const SizedBox(height: 6),
              Text(context.t('help_step3')),
              const SizedBox(height: 6),
              Text(context.t('help_step4')),
              const SizedBox(height: 16),
              Text(context.t('help_need_more'), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(context.t('help_contact')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.t('close')),
          ),
        ],
      ),
    );
  }
}
