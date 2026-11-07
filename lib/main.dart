import 'package:flutter/material.dart';
import 'screens/medication_dashboard_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();
  await NotificationService.instance.requestPermissions();
  runApp(const MedRemindApp());
}

/// MedRemind Application Entry Point.
/// Configured with an accessible, high-contrast visual theme tailored for seniors
/// and individuals requiring clear readability.
class MedRemindApp extends StatelessWidget {
  const MedRemindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedRemind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // High contrast primary slate color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F172A),
          primary: const Color(0xFF0F172A),
          secondary: const Color(0xFF0284C7),
          error: const Color(0xFFDC2626),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        // Senior-friendly text readability
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
          displayMedium: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          headlineMedium: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
          titleLarge: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          bodyLarge: TextStyle(fontSize: 18, color: Color(0xFF1E293B)),
          bodyMedium: TextStyle(fontSize: 16, color: Color(0xFF334155)),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 4,
          shadowColor: Colors.black26,
        ),
      ),
      home: const MedicationDashboardScreen(),
    );
  }
}
