import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _toggleTheme() async {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    
    // Save preference
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    
    // Update theme
    Get.changeThemeMode(_isDarkMode ? ThemeMode.dark : ThemeMode.light);
    
    // Show feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isDarkMode ? 'Dark mode enabled' : 'Light mode enabled'),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFFB39DDB),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _showPrivacyPolicy() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Privacy Policy - Coming Soon!'),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFFB39DDB),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      // Use the simplest launch method
      await launchUrl(uri);
    } catch (e) {
      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open link. Please try again.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Future<void> _openTelegram(String username) async {
    final Uri url = Uri.parse("tg://resolve?domain=$username");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Fallback to web version
      final Uri webUrl = Uri.parse("https://t.me/$username");
      if (!await launchUrl(webUrl, mode: LaunchMode.externalApplication)) {
        Get.snackbar('Error', "Could not open Telegram. Please install the app or check your internet connection.");
      }
    }
  }

  Future<void> _openFacebook(String profileUrl) async {
    final Uri fbWebUrl = Uri.parse(profileUrl);

    if (await canLaunchUrl(fbWebUrl)) {
      await launchUrl(fbWebUrl, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', "Could not open Facebook. Please check your internet connection.");
    }
  }

  Future<void> _openYouTube(String channelUrl) async {
    final Uri url = Uri.parse(channelUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      Get.snackbar('Error', "Could not open YouTube. Please check your internet connection.");
    }
  }

  Future<void> _openEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@specialdayreminder.com',
      query: 'subject=Special Day Reminder - Support Request',
    );
    
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      Get.snackbar('Error', "Could not open email app. Please check if you have an email app installed.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark ? [
              const Color(0xFF121212), // Dark background
              const Color(0xFF1E1E1E), // Slightly lighter dark
              const Color(0xFF2D2D2D), // Even lighter dark
            ] : [
              const Color(0xFFF8F9FF), // Very light purple
              const Color(0xFFF0F2FF), // Light blue-purple
              const Color(0xFFE8EBFF), // Slightly darker purple
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
          children: [
            // Enhanced App Bar
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFB39DDB), // Light lavender
                    Color(0xFFE1BEE7), // Very light purple
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFB39DDB).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AppBar(
                title: const Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
              ),
            ),
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Theme Section
                    _buildSectionCard(
                      title: 'Appearance',
                      children: [
                        _buildListTile(
                          icon: Icons.palette_outlined,
                          title: 'Theme',
                          subtitle: _isDarkMode ? 'Dark Mode' : 'Light Mode',
                          trailing: Switch(
                            value: _isDarkMode,
                            onChanged: (value) => _toggleTheme(),
                            activeColor: const Color(0xFFB39DDB),
                          ),
                          onTap: _toggleTheme,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Privacy & Legal Section
                    _buildSectionCard(
                      title: 'Privacy & Legal',
                      children: [
                        _buildListTile(
                          icon: Icons.privacy_tip_outlined,
                          title: 'Privacy Policy',
                          subtitle: 'Read our privacy policy',
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: _showPrivacyPolicy,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Contact Us Section
                    _buildSectionCard(
                      title: 'Contact Us',
                      children: [
                        _buildSocialButton(
                          icon: Icons.telegram,
                          title: 'Telegram',
                          subtitle: 'Join our community',
                          color: const Color(0xFF0088CC),
                          onTap: () => _openTelegram('tzlOfficial'),
                        ),
                        const SizedBox(height: 12),
                        _buildSocialButton(
                          icon: Icons.facebook,
                          title: 'Facebook',
                          subtitle: 'Follow us on Facebook',
                          color: const Color(0xFF1877F2),
                          onTap: () => _openFacebook('https://www.facebook.com/share/1YRAjdmy5z'),
                        ),
                        const SizedBox(height: 12),
                        _buildSocialButton(
                          icon: Icons.play_circle_outline,
                          title: 'YouTube',
                          subtitle: 'Watch our videos',
                          color: const Color(0xFFFF0000),
                          onTap: () => _openYouTube('https://www.youtube.com/@CodeVanceStudios'),
                        ),
                        const SizedBox(height: 12),
                        // _buildSocialButton(
                        //   icon: Icons.email_outlined,
                        //   title: 'Email Support',
                        //   subtitle: 'Get help via email',
                        //   color: const Color(0xFF34A853),
                        //   onTap: _openEmail,
                        // ),
                      ],
                    ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB39DDB).withOpacity(isDark ? 0.2 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? const Color(0xFFB39DDB) : const Color(0xFF6A4C93),
              ),
            ),
          ),
          ...children,
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFB39DDB).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: const Color(0xFFB39DDB),
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : const Color(0xFF2D3748),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: color.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: color.withOpacity(0.6),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
