import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/theme_controller.dart';

/// Modal dialog providing app settings: Dark/Light Mode and Font Size Adjustment
class SettingsModal extends StatelessWidget {
  const SettingsModal({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        final isDark = ThemeController.instance.isDarkMode;
        final fontScale = ThemeController.instance.fontScale;

        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isDark ? const Color(0xFF334155) : const Color(0xFF0F172A),
              width: 2,
            ),
          ),
          title: Row(
            children: [
              Icon(
                Icons.settings_rounded,
                color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                size: 26,
              ),
              const SizedBox(width: 10),
              Text(
                'App Settings',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Theme Option (Light / Dark)
              Text(
                'APPEARANCE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ThemeController.instance.setThemeMode(ThemeMode.light),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: !isDark ? const Color(0xFF0F172A) : Colors.transparent,
                        foregroundColor: !isDark ? Colors.white : Colors.grey,
                        side: BorderSide(
                          color: !isDark ? const Color(0xFF0F172A) : Colors.grey.shade700,
                          width: 1.8,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.light_mode_rounded, size: 18),
                      label: const Text('Light', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ThemeController.instance.setThemeMode(ThemeMode.dark),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isDark ? const Color(0xFF38BDF8) : Colors.transparent,
                        foregroundColor: isDark ? const Color(0xFF0F172A) : Colors.grey,
                        side: BorderSide(
                          color: isDark ? const Color(0xFF38BDF8) : Colors.grey.shade400,
                          width: 1.8,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.dark_mode_rounded, size: 18),
                      label: const Text('Dark', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 2. Font Size Option
              Text(
                'TEXT ACCESSIBILITY & SIZE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildFontButton('Normal', 1.0, fontScale, isDark),
                  const SizedBox(width: 8),
                  _buildFontButton('Large', 1.15, fontScale, isDark),
                  const SizedBox(width: 8),
                  _buildFontButton('X-Large', 1.30, fontScale, isDark),
                ],
              ),

              const SizedBox(height: 20),

              // 3. Timezone & Alarm Verification
              Text(
                'DEVICE ALARM & TIMEZONE TEST',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await NotificationService.instance.scheduleTestAlarm(seconds: 10);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Color(0xFF0F172A),
                              content: Text(
                                '⏰ Test alarm scheduled for 10 seconds! Lock your phone to test.',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              duration: Duration(seconds: 4),
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                      ),
                      icon: const Icon(Icons.timer_outlined, size: 16),
                      label: const Text(
                        'Test Alarm (10s)',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await NotificationService.instance.showTestNotification();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
                        side: BorderSide(
                          color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                      ),
                      icon: const Icon(Icons.notifications_active_outlined, size: 16),
                      label: const Text(
                        'Test Sound Now',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                foregroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('DONE', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFontButton(String label, double scale, double currentScale, bool isDark) {
    final isSelected = (currentScale - scale).abs() < 0.05;

    return Expanded(
      child: InkWell(
        onTap: () => ThemeController.instance.setFontScale(scale),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A))
                  : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isSelected
                  ? (isDark ? const Color(0xFF0F172A) : Colors.white)
                  : (isDark ? Colors.white70 : const Color(0xFF334155)),
            ),
          ),
        ),
      ),
    );
  }
}
