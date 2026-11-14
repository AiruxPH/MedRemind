import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'screens/main_app_shell.dart';
import 'screens/welcome_onboarding_screen.dart';
import 'services/notification_service.dart';
import 'services/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  await NotificationService.instance.initialize();
  await NotificationService.instance.requestPermissions();
  runApp(const MedRemindApp());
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

        return MaterialApp(
          title: 'MedRemind',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          // Light Theme (Clean slate, high contrast for seniors)
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F172A),
              brightness: Brightness.light,
              primary: const Color(0xFF0F172A),
              secondary: const Color(0xFF0284C7),
              error: const Color(0xFFDC2626),
              surface: Colors.white,
            ),
            scaffoldBackgroundColor: const Color(0xFFF1F5F9),
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              elevation: 3,
              backgroundColor: Color(0xFF0F172A),
              foregroundColor: Colors.white,
            ),
          ),
          // Dark Theme (Comfortable high contrast, non-glare for low light & senior eyes)
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF38BDF8),
              secondary: Color(0xFF38BDF8),
              surface: Color(0xFF1E293B),
              error: Color(0xFFEF4444),
            ),
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              elevation: 3,
              backgroundColor: Color(0xFF1E293B),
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
