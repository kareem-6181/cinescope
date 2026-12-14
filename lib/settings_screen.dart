import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isDark = true;
  bool notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    isDark = AppSettingsTheme.themeMode == ThemeMode.dark;
  }

  void changeTheme(bool value) {
    setState(() {
      isDark = value;
    });

    final mode = value ? ThemeMode.dark : ThemeMode.light;

    AppSettingsTheme.themeMode = mode;
    StorageService.saveThemeMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final secondaryColor = textColor.withValues(alpha: 0.55);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 35),
        children: [
          Container(
            height: 165,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF493516),
                  Color(0xFF211B14),
                  Color(0xFF171923),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -15,
                  top: -20,
                  child: Icon(
                    Icons.settings_rounded,
                    size: 150,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.movie_filter_rounded,
                      color: Color(0xFFFFB52E),
                      size: 35,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Customize Your Experience',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Make CineScope feel just the way you like.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildSectionTitle('Appearance', textColor),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildIconBox(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dark Mode',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            isDark
                                ? 'Dark appearance is enabled'
                                : 'Light appearance is enabled',
                            style: TextStyle(
                              color: secondaryColor,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isDark,
                      activeThumbColor: AppTheme.primaryColor,
                      onChanged: changeTheme,
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _buildThemePreview(
                      context,
                      'Dark',
                      const Color(0xFF090B10),
                      const Color(0xFF171923),
                      isDark,
                    ),
                    const SizedBox(width: 12),
                    _buildThemePreview(
                      context,
                      'Light',
                      const Color(0xFFF5F6FA),
                      Colors.white,
                      !isDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildSectionTitle('Notifications', textColor),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                _buildIconBox(
                  Icons.notifications_active_rounded,
                  Colors.orangeAccent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Push Notifications',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Manage notification preferences',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: notificationsEnabled,
                  activeThumbColor: AppTheme.primaryColor,
                  onChanged: (value) {
                    setState(() {
                      notificationsEnabled = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildSectionTitle('About Application', textColor),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                _buildInfoTile(
                  icon: Icons.movie_creation_outlined,
                  title: 'About CineScope',
                  subtitle: 'Discover your next favorite movie',
                  color: Colors.purpleAccent,
                  textColor: textColor,
                  secondaryColor: secondaryColor,
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'CineScope',
                      applicationVersion: '1.0.0',
                      applicationIcon: const Icon(
                        Icons.movie_filter_rounded,
                        color: AppTheme.primaryColor,
                        size: 35,
                      ),
                      children: [
                        const Text(
                          'CineScope helps you discover movies, explore ratings, and build your personal movie collection.',
                        ),
                      ],
                    );
                  },
                ),
                Divider(
                  height: 1,
                  indent: 75,
                  endIndent: 18,
                  color: textColor.withValues(alpha: 0.08),
                ),
                _buildInfoTile(
                  icon: Icons.info_outline_rounded,
                  title: 'App Version',
                  subtitle: 'Version 1.0.0',
                  color: Colors.blueAccent,
                  textColor: textColor,
                  secondaryColor: secondaryColor,
                ),
                Divider(
                  height: 1,
                  indent: 75,
                  endIndent: 18,
                  color: textColor.withValues(alpha: 0.08),
                ),
                _buildInfoTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy & Security',
                  subtitle: 'Your account and personal information',
                  color: Colors.green,
                  textColor: textColor,
                  secondaryColor: secondaryColor,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          backgroundColor: surfaceColor,
                          title: const Text('Privacy & Security'),
                          content: const Text(
                            'Your account information and saved movie preferences are stored locally on your device.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 35),
          Center(
            child: Column(
              children: [
                const Icon(
                  Icons.movie_filter_rounded,
                  color: AppTheme.primaryColor,
                  size: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  'CINESCOPE',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Discover. Explore. Enjoy.',
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color,
        fontSize: 19,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildIconBox(IconData icon, Color color) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,
        color: color,
        size: 22,
      ),
    );
  }

  Widget _buildThemePreview(
    BuildContext context,
    String title,
    Color background,
    Color surface,
    bool selected,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          changeTheme(title == 'Dark');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppTheme.primaryColor
                  : Colors.grey.withValues(alpha: 0.25),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 32,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: title == 'Dark' ? Colors.white : Colors.black87,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (selected)
                    const Icon(
                      Icons.check_circle,
                      color: AppTheme.primaryColor,
                      size: 16,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color textColor,
    required Color secondaryColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 7,
      ),
      leading: _buildIconBox(icon, color),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          subtitle,
          style: TextStyle(
            color: secondaryColor,
            fontSize: 11,
          ),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        color: secondaryColor,
        size: 14,
      ),
      onTap: onTap,
    );
  }
}