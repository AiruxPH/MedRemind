import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'database/database_helper.dart';
import 'screens/main_app_shell.dart';
import 'screens/welcome_onboarding_screen.dart';
import 'services/firebase_sync_service.dart';
import 'services/notification_service.dart';
import 'services/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  await ThemeController.instance.loadSavedPreferences();
  await NotificationService.instance.initialize();
  await FirebaseSyncService.instance.initialize();
  final onboardingDone = await DatabaseHelper.instance.getAppSetting('onboarding_completed');
  runApp(MedRemindApp(showOnboarding: onboardingDone != 'true'));
}

/// MedRemind Application Entry Point.
class MedRemindApp extends StatelessWidget {
  final bool showOnboarding;

  const MedRemindApp({
    super.key,
    this.showOnboarding = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        final fontScale = ThemeController.instance.fontScale;
        final themeMode = ThemeController.instance.themeMode;
        final palette = ThemeController.instance.palette;

        return MaterialApp(
          title: 'MedRemind',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          // Soft, calm Light Theme built dynamically from the user's selected palette
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: palette.lightPrimary,
              brightness: Brightness.light,
              primary: palette.lightPrimary,
              onPrimary: palette.lightOnPrimary,
              secondary: palette.swatchLight,
              error: const Color(0xFFDC244B),
              surface: palette.lightSurfaceCard,
            ),
            scaffoldBackgroundColor: palette.lightScaffoldBg,
            appBarTheme: AppBarTheme(
              centerTitle: false,
              elevation: 1,
              backgroundColor: palette.lightAppBarBg,
              foregroundColor: palette.lightAppBarFg,
            ),
          ),
          // Soft, low-glare Dark Theme tailored specifically to every selected color palette
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.dark(
              primary: palette.darkPrimary,
              onPrimary: palette.darkOnPrimary,
              secondary: palette.swatchLight,
              surface: palette.darkSurfaceCard,
              error: const Color(0xFFEF536E),
            ),
            scaffoldBackgroundColor: palette.darkScaffoldBg,
            appBarTheme: AppBarTheme(
              centerTitle: false,
              elevation: 1,
              backgroundColor: palette.darkAppBarBg,
              foregroundColor: Colors.white,
            ),
          ),
          builder: (context, child) {
            // Apply fontScale dynamically across entire app
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(fontScale),
              ),
              child: child!,
            );
          },
          home: showOnboarding
              ? const WelcomeOnboardingScreen()
              : const MainAppShell(),
        );
      },
    );
  }
}
