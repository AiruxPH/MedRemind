import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/theme_controller.dart';
import 'main_app_shell.dart';

/// Soft, accessible Welcome and Onboarding Screen shown on first launch.
/// Designed for multi-generational accessibility (seniors and caregivers),
/// introducing offline local notifications, overdose safety checks, and the 3-tab shell.
class WelcomeOnboardingScreen extends StatelessWidget {
  const WelcomeOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final palette = ThemeController.instance.palette;

        return Scaffold(
          backgroundColor: palette.scaffoldBg(isDark),
          appBar: AppBar(
            backgroundColor: palette.appBarBg(isDark),
            foregroundColor: palette.appBarFg(isDark),
            elevation: 0,
            centerTitle: true,
            title: const Text(
              'Welcome to MedRemind',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Branding Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.progressCardBg(isDark),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.border(isDark), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: palette.primary(isDark),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: Icon(
                            Icons.health_and_safety_rounded,
                            color: palette.onPrimary(isDark),
                            size: 44,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'MedRemind',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: palette.progressCardFg(isDark),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            'Calm • Multi-Generational • Safe',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: palette.progressCardFg(isDark),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Calm, accessible medication tracking and hydration management designed for seniors and caregivers.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: palette.progressCardSubtext(isDark),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Feature Highlights Header
                  Text(
                    'KEY SAFETY FEATURES',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: palette.textSecondary(isDark),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Feature 1: Offline Notifications
                  _buildFeatureCard(
                    isDark: isDark,
                    palette: palette,
                    icon: Icons.notifications_active_rounded,
                    iconColor: palette.primary(isDark),
                    iconBgColor: palette.accentSoft(isDark),
                    badgeText: '100% OFFLINE RELIABILITY',
                    badgeColor: palette.primary(isDark),
                    title: 'Offline Notifications & Local Storage',
                    description:
                        'Notifications and records are saved locally on this device. You will receive reliable medication reminders even without Wi-Fi or mobile data.',
                  ),

                  const SizedBox(height: 16),

                  // Feature 2: Overdose Safety Guardrails
                  _buildFeatureCard(
                    isDark: isDark,
                    palette: palette,
                    icon: Icons.shield_rounded,
                    iconColor: const Color(0xFFDC244B),
                    iconBgColor: isDark ? const Color(0xFF3D1F28) : const Color(0xFFFCE8EC),
                    badgeText: 'CRITICAL OVERDOSE GUARD',
                    badgeColor: const Color(0xFFDC244B),
                    title: 'High-Risk Overdose Protection',
                    description:
                        'Sensitive medications (like painkillers and allergy tablets) are protected by mandatory dose verification alerts and warnings to prevent accidental duplicate doses.',
                  ),

                  const SizedBox(height: 16),

                  // Feature 3: Balanced 3-Tab Shell
                  _buildFeatureCard(
                    isDark: isDark,
                    palette: palette,
                    icon: Icons.dashboard_customize_rounded,
                    iconColor: const Color(0xFF50B99B),
                    iconBgColor: isDark ? const Color(0xFF1D362F) : const Color(0xFFE5F6F0),
                    badgeText: 'BALANCED NAVIGATION',
                    badgeColor: const Color(0xFF419E83),
                    title: 'Medications, Progress & Hydration',
                    description:
                        'Your day is organized into three clean, accessible tabs: Medications checklist, Today\'s Progress tracker, and 8-glass daily Hydration tracker.',
                  ),

                  const SizedBox(height: 32),

                  // Large Primary Call-to-Action Button
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 60),
                    child: ElevatedButton(
                      onPressed: () async {
                        await DatabaseHelper.instance
                            .setAppSetting('onboarding_completed', 'true');
                        if (!context.mounted) return;
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const MainAppShell(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.primary(isDark),
                        foregroundColor: palette.onPrimary(isDark),
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'GET STARTED',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward_rounded, size: 24),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureCard({
    required bool isDark,
    required AppThemePalette palette,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String badgeText,
    required Color badgeColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceCard(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border(isDark), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: iconColor.withValues(alpha: 0.35), width: 1.5),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: badgeColor,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: palette.textSecondary(isDark),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
