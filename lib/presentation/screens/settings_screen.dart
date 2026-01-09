import 'package:flutter/material.dart';
import 'dart:ui';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Settings states
  bool _notificationsEnabled = true;
  bool _aiVoiceEnabled = false;
  bool _darkModeEnabled = true;
  bool _autoPauseEnabled = true;
  bool _healthSyncEnabled = false;
  bool _hapticFeedbackEnabled = true;
  String _selectedTheme = 'Dark Neon';
  String _selectedLanguage = 'English';
  String _selectedUnit = 'Metric';

  final List<String> _themes = ['Dark Neon', 'Light', 'Blue Gradient', 'Purple Gradient'];
  final List<String> _languages = ['English', 'Spanish', 'French', 'German', 'Arabic'];
  final List<String> _units = ['Metric', 'Imperial'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          _buildBackground(),

          SafeArea(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),

                  // Header
                  _buildHeader(),

                  SizedBox(height: 30),

                  // Settings Sections
                  _buildNotificationSection(),

                  SizedBox(height: 20),

                  _buildAISection(),

                  SizedBox(height: 20),

                  _buildAppearanceSection(),

                  SizedBox(height: 20),

                  _buildWorkoutSection(),

                  SizedBox(height: 20),

                  _buildLogoutSection(),

                  SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.5,
          colors: [
            Color(0xFF0A1F0A),
            Color(0xFF0A0A0A),
            Colors.black,
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: Colors.greenAccent,
                size: 20,
              ),
            ),
          ),

          Spacer(),

          Text(
            'SETTINGS',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.greenAccent,
              letterSpacing: 2,
              shadows: [
                Shadow(
                  color: Colors.greenAccent.withOpacity(0.8),
                  blurRadius: 15,
                ),
              ],
            ),
          ),

          Spacer(),

          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Icon(
              Icons.settings_rounded,
              color: Colors.greenAccent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSection() {
    return GlassCard(
      padding: EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('NOTIFICATIONS', Icons.notifications_rounded),

          _buildSettingTile(
            title: 'Push Notifications',
            subtitle: 'Receive workout reminders and updates',
            icon: Icons.notifications_active_rounded,
            trailing: _buildCustomSwitch(
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
            ),
          ),

          _buildDivider(),

          _buildSettingTile(
            title: 'Workout Reminders',
            subtitle: 'Daily workout schedule reminders',
            icon: Icons.access_alarm_rounded,
            trailing: _buildCustomSwitch(
              value: _autoPauseEnabled,
              onChanged: (value) {
                setState(() {
                  _autoPauseEnabled = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAISection() {
    return GlassCard(
      padding: EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('AI COACH', Icons.psychology_rounded),

          _buildSettingTile(
            title: 'AI Voice Guidance',
            subtitle: 'Real-time voice feedback during workouts',
            icon: Icons.record_voice_over_rounded,
            trailing: _buildCustomSwitch(
              value: _aiVoiceEnabled,
              onChanged: (value) {
                setState(() {
                  _aiVoiceEnabled = value;
                });
              },
            ),
          ),

          _buildDivider(),

          _buildSettingTile(
            title: 'Health Data Sync',
            subtitle: 'Sync with Apple Health/Google Fit',
            icon: Icons.health_and_safety_rounded,
            trailing: _buildCustomSwitch(
              value: _healthSyncEnabled,
              onChanged: (value) {
                setState(() {
                  _healthSyncEnabled = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceSection() {
    return GlassCard(
      padding: EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('APPEARANCE', Icons.palette_rounded),

          _buildSettingTile(
            title: 'Theme',
            subtitle: _selectedTheme,
            icon: Icons.color_lens_rounded,
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.greenAccent.withOpacity(0.3),
                ),
              ),
              child: Text(
                _selectedTheme,
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onTap: () => _showThemeSelector(),
          ),

          _buildDivider(),

          _buildSettingTile(
            title: 'Language',
            subtitle: _selectedLanguage,
            icon: Icons.language_rounded,
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blueAccent.withOpacity(0.3),
                ),
              ),
              child: Text(
                _selectedLanguage,
                style: TextStyle(
                  color: Colors.blueAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onTap: () => _showLanguageSelector(),
          ),

          _buildDivider(),

          _buildSettingTile(
            title: 'Units',
            subtitle: _selectedUnit,
            icon: Icons.straighten_rounded,
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orangeAccent.withOpacity(0.3),
                ),
              ),
              child: Text(
                _selectedUnit,
                style: TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onTap: () => _showUnitSelector(),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutSection() {
    return GlassCard(
      padding: EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('WORKOUT', Icons.fitness_center_rounded),

          _buildSettingTile(
            title: 'Auto-pause Workout',
            subtitle: 'Pause when no movement detected',
            icon: Icons.pause_circle_rounded,
            trailing: _buildCustomSwitch(
              value: _autoPauseEnabled,
              onChanged: (value) {
                setState(() {
                  _autoPauseEnabled = value;
                });
              },
            ),
          ),

          _buildDivider(),

          _buildSettingTile(
            title: 'Haptic Feedback',
            subtitle: 'Vibrations during workouts',
            icon: Icons.vibration_rounded,
            trailing: _buildCustomSwitch(
              value: _hapticFeedbackEnabled,
              onChanged: (value) {
                setState(() {
                  _hapticFeedbackEnabled = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutSection() {
    return GlassCard(
      padding: EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('ACCOUNT', Icons.person_rounded),

          _buildSettingTile(
            title: 'Logout',
            subtitle: 'Sign out of your account',
            icon: Icons.logout_rounded,
            iconColor: Colors.redAccent,
            textColor: Colors.redAccent,
            trailing: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.redAccent.withOpacity(0.1),
                border: Border.all(
                  color: Colors.redAccent.withOpacity(0.3),
                ),
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                color: Colors.redAccent,
                size: 16,
              ),
            ),
            onTap: _showLogoutDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.greenAccent,
            size: 20,
          ),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: Colors.greenAccent,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget trailing,
    Color iconColor = Colors.greenAccent,
    Color textColor = Colors.white,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.zero,
        child: Container(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconColor.withOpacity(0.1),
                  border: Border.all(
                    color: iconColor.withOpacity(0.3),
                  ),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),

              SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 12),

              trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomSwitch({
    required bool value,
    required Function(bool) onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        width: 50,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: value
              ? LinearGradient(
            colors: [Colors.greenAccent, Colors.lightGreenAccent],
          )
              : LinearGradient(
            colors: [
              Colors.white.withOpacity(0.1),
              Colors.white.withOpacity(0.05),
            ],
          ),
          border: Border.all(
            color: value ? Colors.greenAccent.withOpacity(0.5) : Colors.white.withOpacity(0.2),
            width: 2,
          ),
          boxShadow: value
              ? [
            BoxShadow(
              color: Colors.greenAccent.withOpacity(0.4),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ]
              : null,
        ),
        child: AnimatedAlign(
          duration: Duration(milliseconds: 300),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.all(2),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? Colors.white : Colors.grey[400],
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      height: 1,
      color: Colors.white.withOpacity(0.1),
    );
  }

  void _showThemeSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ThemeSelectorModal(
        themes: _themes,
        selectedTheme: _selectedTheme,
        onThemeSelected: (theme) {
          setState(() {
            _selectedTheme = theme;
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SelectorModal(
        title: 'Select Language',
        options: _languages,
        selectedOption: _selectedLanguage,
        onOptionSelected: (language) {
          setState(() {
            _selectedLanguage = language;
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showUnitSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SelectorModal(
        title: 'Select Units',
        options: _units,
        selectedOption: _selectedUnit,
        onOptionSelected: (unit) {
          setState(() {
            _selectedUnit = unit;
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => LogoutDialog(
        onLogout: () {
          // Handle logout logic here
          Navigator.popUntil(context, (route) => route.isFirst);
        },
      ),
    );
  }
}

class ThemeSelectorModal extends StatelessWidget {
  final List<String> themes;
  final String selectedTheme;
  final Function(String) onThemeSelected;

  const ThemeSelectorModal({
    super.key,
    required this.themes,
    required this.selectedTheme,
    required this.onThemeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(20),
      child: GlassCard(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Theme',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.greenAccent,
              ),
            ),

            SizedBox(height: 20),

            ...themes.map((theme) => _buildThemeOption(theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(String theme) {
    final isSelected = theme == selectedTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onThemeSelected(theme),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          margin: EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? Colors.greenAccent.withOpacity(0.1) : Colors.transparent,
            border: Border.all(
              color: isSelected ? Colors.greenAccent.withOpacity(0.5) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.greenAccent : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? Colors.greenAccent : Colors.grey[400]!,
                  ),
                ),
                child: isSelected
                    ? Icon(
                  Icons.check_rounded,
                  color: Colors.black,
                  size: 14,
                )
                    : null,
              ),
              SizedBox(width: 12),
              Text(
                theme,
                style: TextStyle(
                  color: isSelected ? Colors.greenAccent : Colors.white,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SelectorModal extends StatelessWidget {
  final String title;
  final List<String> options;
  final String selectedOption;
  final Function(String) onOptionSelected;

  const SelectorModal({
    super.key,
    required this.title,
    required this.options,
    required this.selectedOption,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(20),
      child: GlassCard(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.greenAccent,
              ),
            ),

            SizedBox(height: 20),

            ...options.map((option) => _buildOption(option)),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(String option) {
    final isSelected = option == selectedOption;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onOptionSelected(option),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          margin: EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? Colors.greenAccent.withOpacity(0.1) : Colors.transparent,
            border: Border.all(
              color: isSelected ? Colors.greenAccent.withOpacity(0.5) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.greenAccent : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? Colors.greenAccent : Colors.grey[400]!,
                  ),
                ),
                child: isSelected
                    ? Icon(
                  Icons.check_rounded,
                  color: Colors.black,
                  size: 14,
                )
                    : null,
              ),
              SizedBox(width: 12),
              Text(
                option,
                style: TextStyle(
                  color: isSelected ? Colors.greenAccent : Colors.white,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LogoutDialog extends StatelessWidget {
  final VoidCallback onLogout;

  const LogoutDialog({
    super.key,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.redAccent.withOpacity(0.1),
                border: Border.all(
                  color: Colors.redAccent.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.logout_rounded,
                color: Colors.redAccent,
                size: 30,
              ),
            ),

            SizedBox(height: 20),

            Text(
              'Logout?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),

            SizedBox(height: 12),

            Text(
              'Are you sure you want to sign out of your account?',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
              textAlign: TextAlign.center, // ✅ Text widget ke andar daalo
            ),

            SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.greenAccent.withOpacity(0.5),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'CANCEL',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 12),

                Expanded(
                  child: GestureDetector(
                    onTap: onLogout,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: LinearGradient(
                          colors: [Colors.redAccent, Colors.orangeAccent],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'LOGOUT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// GlassCard Widget
class GlassCard extends StatelessWidget {
  final Widget? child;
  final EdgeInsets? padding;
  final double? height;
  final double? width;

  const GlassCard({
    super.key,
    this.child,
    this.padding,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.02),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: padding ?? EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}