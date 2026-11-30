import 'package:flutter/material.dart';
import '../services/theme_controller.dart';

/// Modal dialog providing app settings: Dark/Light Mode, Color Theme Palette, and Font Size Adjustment
class SettingsModal extends StatelessWidget {
  const SettingsModal({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        final isDark = ThemeController.instance.isDarkMode;
        final fontScale = ThemeController.instance.fontScale;
        final palette = ThemeController.instance.palette;
        final selectedColorTheme = ThemeController.instance.colorTheme;

        return AlertDialog(
          backgroundColor: palette.surfaceCard(isDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: palette.border(isDark),
              width: 1.8,
            ),
          ),
          title: Row(
            children: [
              Icon(
                Icons.settings_rounded,
                color: palette.primary(isDark),
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'App Settings',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: palette.textPrimary(isDark),
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Theme Mode Option (Light / Dark)
                Text(
                  'APPEARANCE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: palette.primary(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => ThemeController.instance.setThemeMode(ThemeMode.light),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: !isDark ? palette.primary(false) : Colors.transparent,
                          foregroundColor: !isDark ? palette.onPrimary(false) : palette.textSecondary(isDark),
                          side: BorderSide(
                            color: !isDark ? palette.primary(false) : palette.border(isDark),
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
                          backgroundColor: isDark ? palette.primary(true) : Colors.transparent,
                          foregroundColor: isDark ? palette.onPrimary(true) : palette.textSecondary(isDark),
                          side: BorderSide(
                            color: isDark ? palette.primary(true) : palette.border(isDark),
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

                // 2. Color Theme Palette Selector (Works seamlessly in both Light and Dark Mode)
                Text(
                  'COLOR THEME',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: palette.primary(isDark),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose a soft color palette (adapts automatically in Dark Mode)',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary(isDark),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppThemePalette.allPalettes.values.map((option) {
                    final isSelected = selectedColorTheme == option.theme;
                    return InkWell(
                      onTap: () => ThemeController.instance.setColorTheme(option.theme),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? option.accentSoft(isDark)
                              : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? option.primary(isDark) : palette.border(isDark),
                            width: isSelected ? 2.2 : 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Paired color swatch circles matching the Coolors palette
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: option.swatchLight,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(-5, 0),
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: option.swatchDeep,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              option.name,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                                color: isSelected
                                    ? option.primary(isDark)
                                    : palette.textPrimary(isDark),
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 4),
                              Icon(Icons.check_circle_rounded, size: 15, color: option.primary(isDark)),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                // 3. Font Size Option
                Text(
                  'TEXT ACCESSIBILITY & SIZE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: palette.primary(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildFontButton('Normal', 1.0, fontScale, isDark, palette),
                    const SizedBox(width: 8),
                    _buildFontButton('Large', 1.15, fontScale, isDark, palette),
                    const SizedBox(width: 8),
                    _buildFontButton('X-Large', 1.30, fontScale, isDark, palette),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.primary(isDark),
                foregroundColor: palette.onPrimary(isDark),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('DONE', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFontButton(
    String label,
    double scale,
    double currentScale,
    bool isDark,
    AppThemePalette palette,
  ) {
    final isSelected = (currentScale - scale).abs() < 0.05;

    return Expanded(
      child: InkWell(
        onTap: () => ThemeController.instance.setFontScale(scale),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? palette.primary(isDark) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? palette.primary(isDark) : palette.border(isDark),
              width: 1.5,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? palette.onPrimary(isDark)
                    : palette.textSecondary(isDark),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
