import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/theme_controller.dart';
import 'hydration_screen.dart';
import 'medication_dashboard_screen.dart';
import 'todays_progress_screen.dart';

/// Main Application Shell hosting the core tabs of MedRemind.
/// Uses the active [AppThemePalette] so Light & Dark modes and every selectable
/// color theme stay soft, cohesive, and comfortable on the eyes.
class MainAppShell extends StatefulWidget {
  final int initialTabIndex;

  const MainAppShell({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  late int _currentIndex;

  final List<Widget> _tabs = const [
    MedicationDashboardScreen(),
    TodaysProgressScreen(),
    HydrationScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex.clamp(0, 2);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.instance.requestPermissions();
    });
  }

  void _onTabTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final palette = ThemeController.instance.palette;

        return Scaffold(
          backgroundColor: palette.scaffoldBg(isDark),
          // IndexedStack preserves state and scroll positions of tabs
          body: IndexedStack(
            index: _currentIndex,
            children: _tabs,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: palette.navBarBg(isDark),
              border: Border(
                top: BorderSide(color: palette.border(isDark), width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: _onTabTapped,
                backgroundColor: palette.navBarBg(isDark),
                selectedItemColor: palette.navBarSelected(isDark),
                unselectedItemColor: palette.navBarUnselected(isDark),
                selectedFontSize: 13,
                unselectedFontSize: 12,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
                iconSize: 26,
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 4.0),
                      child: Icon(Icons.medication_rounded),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 4.0),
                      child: Icon(Icons.medication_liquid_rounded),
                    ),
                    label: 'Medications',
                    tooltip: 'Medication Schedule & Checklist',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 4.0),
                      child: Icon(Icons.task_alt_rounded),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 4.0),
                      child: Icon(Icons.check_circle_rounded),
                    ),
                    label: "Today's Progress",
                    tooltip: "Today's Progress & Checklist",
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 4.0),
                      child: Icon(Icons.water_drop_outlined),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 4.0),
                      child: Icon(Icons.water_drop_rounded),
                    ),
                    label: 'Hydration',
                    tooltip: 'Daily Hydration Tracker',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
