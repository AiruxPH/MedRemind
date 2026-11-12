import 'package:flutter/material.dart';
import 'emergency_info_screen.dart';
import 'hydration_screen.dart';
import 'medication_dashboard_screen.dart';

/// Main Application Shell hosting the core three tabs of MedRemind.
/// Provides a balanced, high-contrast, multi-generational navigation interface
/// via a prominent BottomNavigationBar with large icons and clear text labels.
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
    HydrationScreen(),
    EmergencyInfoScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex;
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      // IndexedStack preserves state and scroll positions of tabs
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F172A),
          border: Border(
            top: BorderSide(color: Color(0xFF1E293B), width: 2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            backgroundColor: const Color(0xFF0F172A),
            selectedItemColor: const Color(0xFF38BDF8),
            unselectedItemColor: const Color(0xFF94A3B8),
            selectedFontSize: 15,
            unselectedFontSize: 13,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
            iconSize: 32,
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
                  child: Icon(Icons.water_drop_outlined),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4.0),
                  child: Icon(Icons.water_drop_rounded),
                ),
                label: 'Hydration',
                tooltip: 'Daily Hydration Tracker',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4.0),
                  child: Icon(Icons.emergency_outlined),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4.0),
                  child: Icon(Icons.emergency_rounded),
                ),
                label: 'Emergency',
                tooltip: 'Emergency Contacts & SOS',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
