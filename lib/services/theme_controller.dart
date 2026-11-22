import 'package:flutter/material.dart';
import '../database/database_helper.dart';

/// Available calm, soft color themes derived from the user's Coolors palette.
enum AppColorTheme {
  calmTeal,
  softMint,
  berryRose,
  warmHoney,
  sunsetCoral,
}

/// Complete Light & Dark mode color tokens for each selectable color theme.
/// Designed to feel soft, balanced, and non-punchy in both Light and Dark modes.
class AppThemePalette {
  final AppColorTheme theme;
  final String id;
  final String name;
  final Color swatchLight;
  final Color swatchDeep;

  // Light Mode tokens
  final Color lightScaffoldBg;
  final Color lightSurfaceCard;
  final Color lightAppBarBg;
  final Color lightAppBarFg;
  final Color lightPrimary;
  final Color lightOnPrimary;
  final Color lightAccentSoft;
  final Color lightBorder;
  final Color lightProgressCardBg;
  final Color lightProgressCardFg;

  // Dark Mode tokens
  final Color darkScaffoldBg;
  final Color darkSurfaceCard;
  final Color darkAppBarBg;
  final Color darkPrimary;
  final Color darkOnPrimary;
  final Color darkAccentSoft;
  final Color darkBorder;
  final Color darkDrawerBg;

  const AppThemePalette({
    required this.theme,
    required this.id,
    required this.name,
    required this.swatchLight,
    required this.swatchDeep,
    required this.lightScaffoldBg,
    required this.lightSurfaceCard,
    required this.lightAppBarBg,
    required this.lightAppBarFg,
    required this.lightPrimary,
    required this.lightOnPrimary,
    required this.lightAccentSoft,
    required this.lightBorder,
    required this.lightProgressCardBg,
    required this.lightProgressCardFg,
    required this.darkScaffoldBg,
    required this.darkSurfaceCard,
    required this.darkAppBarBg,
    required this.darkPrimary,
    required this.darkOnPrimary,
    required this.darkAccentSoft,
    required this.darkBorder,
    required this.darkDrawerBg,
  });

  Color scaffoldBg(bool isDark) => isDark ? darkScaffoldBg : lightScaffoldBg;
  Color surfaceCard(bool isDark) => isDark ? darkSurfaceCard : lightSurfaceCard;
  Color appBarBg(bool isDark) => isDark ? darkAppBarBg : lightAppBarBg;
  Color appBarFg(bool isDark) => isDark ? Colors.white : lightAppBarFg;
  Color appBarSubtitle(bool isDark) =>
      isDark ? Colors.white70 : lightAppBarFg.withValues(alpha: 0.8);
  Color primary(bool isDark) => isDark ? darkPrimary : lightPrimary;
  Color onPrimary(bool isDark) => isDark ? darkOnPrimary : lightOnPrimary;
  Color accentSoft(bool isDark) => isDark ? darkAccentSoft : lightAccentSoft;
  Color border(bool isDark) => isDark ? darkBorder : lightBorder;
  Color drawerBg(bool isDark) => isDark ? darkDrawerBg : lightSurfaceCard;
  Color drawerFg(bool isDark) => isDark ? Colors.white : const Color(0xFF1E293B);
  Color drawerSubtext(bool isDark) =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color navBarBg(bool isDark) => isDark ? darkAppBarBg : Colors.white;
  Color navBarSelected(bool isDark) => isDark ? darkPrimary : lightPrimary;
  Color navBarUnselected(bool isDark) =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color progressCardBg(bool isDark) => isDark ? darkSurfaceCard : lightProgressCardBg;
  Color progressCardFg(bool isDark) => isDark ? Colors.white : lightProgressCardFg;
  Color progressCardSubtext(bool isDark) =>
      isDark ? const Color(0xFFCBD5E1) : lightProgressCardFg.withValues(alpha: 0.85);
  Color textPrimary(bool isDark) =>
      isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B);
  Color textSecondary(bool isDark) =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  static const Map<AppColorTheme, AppThemePalette> allPalettes = {
    // 1. Calm Teal (Default): #73B7B8 & #52A1A3
    AppColorTheme.calmTeal: AppThemePalette(
      theme: AppColorTheme.calmTeal,
      id: 'calm_teal',
      name: 'Calm Teal',
      swatchLight: Color(0xFF73B7B8),
      swatchDeep: Color(0xFF52A1A3),
      lightScaffoldBg: Color(0xFFF3F8F8),
      lightSurfaceCard: Colors.white,
      lightAppBarBg: Color(0xFF52A1A3),
      lightAppBarFg: Colors.white,
      lightPrimary: Color(0xFF52A1A3),
      lightOnPrimary: Colors.white,
      lightAccentSoft: Color(0xFFE6F4F4),
      lightBorder: Color(0xFFCDE2E2),
      lightProgressCardBg: Color(0xFF42888A),
      lightProgressCardFg: Colors.white,
      darkScaffoldBg: Color(0xFF111A1B),
      darkSurfaceCard: Color(0xFF1A2728),
      darkAppBarBg: Color(0xFF162223),
      darkPrimary: Color(0xFF73B7B8),
      darkOnPrimary: Color(0xFF0E1D1E),
      darkAccentSoft: Color(0xFF1F3637),
      darkBorder: Color(0xFF2B4344),
      darkDrawerBg: Color(0xFF141F20),
    ),

    // 2. Soft Mint: #76C8B1 & #50B99B
    AppColorTheme.softMint: AppThemePalette(
      theme: AppColorTheme.softMint,
      id: 'soft_mint',
      name: 'Soft Mint',
      swatchLight: Color(0xFF76C8B1),
      swatchDeep: Color(0xFF50B99B),
      lightScaffoldBg: Color(0xFFF2F9F6),
      lightSurfaceCard: Colors.white,
      lightAppBarBg: Color(0xFF50B99B),
      lightAppBarFg: Colors.white,
      lightPrimary: Color(0xFF419E83),
      lightOnPrimary: Colors.white,
      lightAccentSoft: Color(0xFFE5F6F0),
      lightBorder: Color(0xFFC9E6DC),
      lightProgressCardBg: Color(0xFF3D927A),
      lightProgressCardFg: Colors.white,
      darkScaffoldBg: Color(0xFF101A17),
      darkSurfaceCard: Color(0xFF182823),
      darkAppBarBg: Color(0xFF15231F),
      darkPrimary: Color(0xFF76C8B1),
      darkOnPrimary: Color(0xFF0D1E19),
      darkAccentSoft: Color(0xFF1D362F),
      darkBorder: Color(0xFF29473E),
      darkDrawerBg: Color(0xFF131F1B),
    ),

    // 3. Berry Rose: #DC244B & #AF1D3C
    AppColorTheme.berryRose: AppThemePalette(
      theme: AppColorTheme.berryRose,
      id: 'berry_rose',
      name: 'Berry Rose',
      swatchLight: Color(0xFFDC244B),
      swatchDeep: Color(0xFFAF1D3C),
      lightScaffoldBg: Color(0xFFFDF5F7),
      lightSurfaceCard: Colors.white,
      lightAppBarBg: Color(0xFFAF1D3C),
      lightAppBarFg: Colors.white,
      lightPrimary: Color(0xFFAF1D3C),
      lightOnPrimary: Colors.white,
      lightAccentSoft: Color(0xFFFCE8EC),
      lightBorder: Color(0xFFEDC9D1),
      lightProgressCardBg: Color(0xFF961A35),
      lightProgressCardFg: Colors.white,
      darkScaffoldBg: Color(0xFF1A1114),
      darkSurfaceCard: Color(0xFF281A1F),
      darkAppBarBg: Color(0xFF23161A),
      darkPrimary: Color(0xFFEA5E7B),
      darkOnPrimary: Color(0xFF220910),
      darkAccentSoft: Color(0xFF3D1F28),
      darkBorder: Color(0xFF4D2934),
      darkDrawerBg: Color(0xFF1F1417),
    ),

    // 4. Warm Honey: #F6CB52 & #F3B816
    AppColorTheme.warmHoney: AppThemePalette(
      theme: AppColorTheme.warmHoney,
      id: 'warm_honey',
      name: 'Warm Honey',
      swatchLight: Color(0xFFF6CB52),
      swatchDeep: Color(0xFFF3B816),
      lightScaffoldBg: Color(0xFFFDFBF3),
      lightSurfaceCard: Colors.white,
      lightAppBarBg: Color(0xFFF6CB52),
      lightAppBarFg: Color(0xFF1E293B),
      lightPrimary: Color(0xFFC59109),
      lightOnPrimary: Colors.white,
      lightAccentSoft: Color(0xFFFEF6DC),
      lightBorder: Color(0xFFEDE0B8),
      lightProgressCardBg: Color(0xFF9F7409),
      lightProgressCardFg: Colors.white,
      darkScaffoldBg: Color(0xFF1A1710),
      darkSurfaceCard: Color(0xFF282318),
      darkAppBarBg: Color(0xFF221E14),
      darkPrimary: Color(0xFFF6CB52),
      darkOnPrimary: Color(0xFF231B05),
      darkAccentSoft: Color(0xFF3A3018),
      darkBorder: Color(0xFF4D4020),
      darkDrawerBg: Color(0xFF1E1B12),
    ),

    // 5. Sunset Coral: #F05A29 & #D23F0F
    AppColorTheme.sunsetCoral: AppThemePalette(
      theme: AppColorTheme.sunsetCoral,
      id: 'sunset_coral',
      name: 'Sunset Coral',
      swatchLight: Color(0xFFF05A29),
      swatchDeep: Color(0xFFD23F0F),
      lightScaffoldBg: Color(0xFFFDF6F3),
      lightSurfaceCard: Colors.white,
      lightAppBarBg: Color(0xFFD23F0F),
      lightAppBarFg: Colors.white,
      lightPrimary: Color(0xFFD23F0F),
      lightOnPrimary: Colors.white,
      lightAccentSoft: Color(0xFFFDECE6),
      lightBorder: Color(0xFFEFD0C5),
      lightProgressCardBg: Color(0xFFB33810),
      lightProgressCardFg: Colors.white,
      darkScaffoldBg: Color(0xFF1B1310),
      darkSurfaceCard: Color(0xFF2A1D18),
      darkAppBarBg: Color(0xFF241814),
      darkPrimary: Color(0xFFF27B53),
      darkOnPrimary: Color(0xFF250C04),
      darkAccentSoft: Color(0xFF3E241B),
      darkBorder: Color(0xFF523024),
      darkDrawerBg: Color(0xFF201613),
    ),
  };

  static AppThemePalette fromId(String? id) {
    for (final p in allPalettes.values) {
      if (p.id == id) return p;
    }
    return allPalettes[AppColorTheme.calmTeal]!;
  }
}

/// App Theme and Accessibility Controller for MedRemind.
/// Provides reactive ThemeMode switching (Light / Dark), selectable soft Color Themes,
/// and Font Scale adjustments, persisted locally in SQLite.
class ThemeController extends ChangeNotifier {
  ThemeController._internal();
  static final ThemeController instance = ThemeController._internal();
  factory ThemeController() => instance;

  ThemeMode _themeMode = ThemeMode.light;
  AppColorTheme _colorTheme = AppColorTheme.calmTeal;
  double _fontScale = 1.0; // 1.0 = Default, 1.15 = Large, 1.30 = Extra Large

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  AppColorTheme get colorTheme => _colorTheme;
  AppThemePalette get palette => AppThemePalette.allPalettes[_colorTheme]!;
  double get fontScale => _fontScale;

  /// Loads saved theme mode, color theme, and font scale from SQLite on startup.
  Future<void> loadSavedPreferences() async {
    try {
      final savedMode = await DatabaseHelper.instance.getAppSetting('theme_mode');
      final savedColor = await DatabaseHelper.instance.getAppSetting('color_theme');
      final savedScale = await DatabaseHelper.instance.getAppSetting('font_scale');

      if (savedMode == 'dark') {
        _themeMode = ThemeMode.dark;
      } else if (savedMode == 'light') {
        _themeMode = ThemeMode.light;
      }

      if (savedColor != null) {
        _colorTheme = AppThemePalette.fromId(savedColor).theme;
      }

      if (savedScale != null) {
        final parsed = double.tryParse(savedScale);
        if (parsed != null && parsed >= 0.8 && parsed <= 1.5) {
          _fontScale = parsed;
        }
      }

      notifyListeners();
    } catch (_) {}
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
      DatabaseHelper.instance
          .setAppSetting('theme_mode', mode == ThemeMode.dark ? 'dark' : 'light');
    }
  }

  void toggleTheme() {
    setThemeMode(_themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  void setColorTheme(AppColorTheme theme) {
    if (_colorTheme != theme) {
      _colorTheme = theme;
      notifyListeners();
      DatabaseHelper.instance
          .setAppSetting('color_theme', AppThemePalette.allPalettes[theme]!.id);
    }
  }

  void setFontScale(double scale) {
    if (_fontScale != scale) {
      _fontScale = scale;
      notifyListeners();
      DatabaseHelper.instance.setAppSetting('font_scale', scale.toString());
    }
  }
}
