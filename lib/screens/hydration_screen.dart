import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/theme_controller.dart';

/// Senior-Friendly, High-Contrast Hydration Screen.
/// Features a massive visual counter for an 8-glass daily target,
/// configurable interval reminders (Every 1h, 2h, 3h, 4h between 8 AM - 8 PM),
/// and fast 1-tap logging for glasses and full bottles.
class HydrationScreen extends StatefulWidget {
  const HydrationScreen({super.key});

  @override
  State<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends State<HydrationScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  static const int _targetGlasses = 8;
  static const int _mlPerGlass = 250;

  int _glassesDrunk = 0;
  bool _isLoading = true;

  // Hydration Reminder Settings (Default turned off)
  bool _remindersEnabled = false;
  int _intervalHours = 2;

  @override
  void initState() {
    super.initState();
    _loadLocalHydration();
  }

  /// Loads today's persisted water intake and reminder settings from SQLite.
  Future<void> _loadLocalHydration() async {
    try {
      final savedGlasses = await _dbHelper.getHydrationGlasses();
      final reminderSettings = await _dbHelper.getHydrationReminderSettings();

      if (mounted) {
        setState(() {
          _glassesDrunk = savedGlasses;
          _remindersEnabled = reminderSettings['enabled'] as bool;
          _intervalHours = reminderSettings['intervalHours'] as int;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Updates and persists the current glass count to local SQLite.
  Future<void> _updateCount(int newCount) async {
    final clamped = newCount < 0 ? 0 : (newCount > 24 ? 24 : newCount);
    setState(() {
      _glassesDrunk = clamped;
    });
    await _dbHelper.setHydrationGlasses(clamped);
  }

  Future<void> _addGlasses(int count) async {
    await _updateCount(_glassesDrunk + count);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0284C7),
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            const Icon(Icons.water_drop_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                count == 1 ? '+1 Glass (250 ml) logged!' : '+$count Glasses (500 ml) logged!',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeGlass() async {
    if (_glassesDrunk > 0) {
      await _updateCount(_glassesDrunk - 1);
    }
  }

  Future<void> _resetToday() async {
    await _updateCount(0);
  }

  /// Updates reminder preferences and syncs background alarms
  Future<void> _toggleReminders(bool value) async {
    setState(() => _remindersEnabled = value);
    await _dbHelper.setHydrationReminderSettings(
      enabled: value,
      intervalHours: _intervalHours,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: value ? const Color(0xFF15803D) : const Color(0xFF475569),
        duration: const Duration(seconds: 2),
        content: Text(
          value
              ? '💧 Hydration reminders enabled (Every $_intervalHours hrs)'
              : 'Hydration reminders paused.',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  Future<void> _changeInterval(int hours) async {
    setState(() => _intervalHours = hours);
    await _dbHelper.setHydrationReminderSettings(
      enabled: _remindersEnabled,
      intervalHours: hours,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0284C7),
        duration: const Duration(seconds: 2),
        content: Text(
          '💧 Reminders updated: Every $hours hours during waking hours (8 AM - 8 PM).',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool goalMet = _glassesDrunk >= _targetGlasses;
    final double progress = (_glassesDrunk / _targetGlasses).clamp(0.0, 1.0);
    final int totalMl = _glassesDrunk * _mlPerGlass;
    final int targetMl = _targetGlasses * _mlPerGlass;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = ThemeController.instance.palette;
    final Color activeColor = goalMet ? const Color(0xFF50B99B) : palette.primary(isDark);

    return Scaffold(
      backgroundColor: palette.scaffoldBg(isDark),
      appBar: AppBar(
        backgroundColor: palette.appBarBg(isDark),
        foregroundColor: palette.appBarFg(isDark),
        elevation: 1,
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hydration',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
                color: palette.appBarFg(isDark),
              ),
            ),
            Text(
              'Offline 8-Glass Daily Goal',
              style: TextStyle(
                fontSize: 14,
                color: palette.appBarSubtitle(isDark),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: palette.primary(isDark),
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. TOP REMINDER CONTROLLER CARD
                    _buildReminderControllerCard(isDark, palette),

                    const SizedBox(height: 18),

                    // 2. MASSIVE VISUAL COUNTER CARD
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: palette.surfaceCard(isDark),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: activeColor,
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: goalMet
                                  ? (isDark ? const Color(0xFF1D362F) : const Color(0xFFE5F6F0))
                                  : palette.accentSoft(isDark),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: activeColor,
                                width: 1.8,
                              ),
                            ),
                            child: Text(
                              goalMet ? 'DAILY GOAL REACHED! 🎉' : 'DAILY HYDRATION TARGET',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: activeColor,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // MASSIVE NUMERICAL DISPLAY
                          Text(
                            '$_glassesDrunk',
                            style: TextStyle(
                              fontSize: 104,
                              height: 1.0,
                              fontWeight: FontWeight.w900,
                              color: activeColor,
                              letterSpacing: -2,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'of $_targetGlasses glasses completed',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: palette.textPrimary(isDark),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '$totalMl ml / $targetMl ml total volume',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: palette.textSecondary(isDark),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // High Contrast Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 20,
                              backgroundColor: palette.border(isDark),
                              valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // 8 Visual Glass Indicators
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: List.generate(_targetGlasses, (index) {
                              final isDrank = index < _glassesDrunk;
                              return Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isDrank
                                      ? palette.primary(isDark)
                                      : palette.scaffoldBg(isDark),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDrank
                                        ? palette.primary(isDark)
                                        : palette.border(isDark),
                                    width: 2.0,
                                  ),
                                ),
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  color: isDrank
                                      ? palette.onPrimary(isDark)
                                      : palette.textSecondary(isDark),
                                  size: 26,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 3. FAST LOGGING ACTION BUTTONS (Glass + Bottle)
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 60),
                            child: ElevatedButton.icon(
                              onPressed: () => _addGlasses(1),
                              icon: const Icon(Icons.add_circle, size: 26),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '+1 GLASS (250 ML)',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.primary(isDark),
                                foregroundColor: palette.onPrimary(isDark),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 60),
                            child: ElevatedButton.icon(
                              onPressed: () => _addGlasses(2),
                              icon: const Icon(Icons.local_drink_rounded, size: 22),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '+2 BOTTLE',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.accentSoft(isDark),
                                foregroundColor: palette.primary(isDark),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                                elevation: 1,
                                side: BorderSide(color: palette.primary(isDark), width: 1.8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // 4. SECONDARY ACTIONS: REMOVE & RESET
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _glassesDrunk > 0 ? _removeGlass : null,
                              icon: const Icon(Icons.remove_circle_outline, size: 22),
                              label: const Text(
                                'REMOVE 1',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: palette.textPrimary(isDark),
                                side: BorderSide(
                                  color: palette.border(isDark),
                                  width: 1.8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _glassesDrunk > 0 ? _resetToday : null,
                              icon: const Icon(Icons.refresh_rounded, size: 22),
                              label: const Text(
                                'RESET',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFDC244B),
                                side: const BorderSide(color: Color(0xFFDC244B), width: 1.8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Offline Local Storage Info Note
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: palette.surfaceCard(isDark),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: palette.border(isDark),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.save_rounded,
                            size: 20,
                            color: palette.textSecondary(isDark),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Saved on this device • No internet needed',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: palette.textSecondary(isDark),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// Top Reminder Scheduler Control Card
  Widget _buildReminderControllerCard(bool isDark, AppThemePalette palette) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceCard(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _remindersEnabled ? palette.primary(isDark) : palette.border(isDark),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Title + Switch
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _remindersEnabled
                      ? palette.accentSoft(isDark)
                      : palette.scaffoldBg(isDark),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.notifications_active_rounded,
                  size: 24,
                  color: _remindersEnabled
                      ? palette.primary(isDark)
                      : palette.textSecondary(isDark),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hydration Reminders',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: palette.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      _remindersEnabled
                          ? 'Active every $_intervalHours hours (8 AM – 8 PM)'
                          : 'Reminders are currently paused',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _remindersEnabled
                            ? palette.primary(isDark)
                            : palette.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _remindersEnabled,
                onChanged: _toggleReminders,
                activeTrackColor: palette.primary(isDark),
              ),
            ],
          ),

          if (_remindersEnabled) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: palette.border(isDark)),
            const SizedBox(height: 12),
            Text(
              'REMINDER INTERVAL:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: palette.textSecondary(isDark),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [1, 2, 3, 4].map((hours) {
                final isSelected = _intervalHours == hours;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: InkWell(
                      onTap: () => _changeInterval(hours),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? palette.primary(isDark)
                              : palette.scaffoldBg(isDark),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? palette.primary(isDark)
                                : palette.border(isDark),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          'Every ${hours}h',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: isSelected
                                ? palette.onPrimary(isDark)
                                : palette.textPrimary(isDark),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF064E3B).withValues(alpha: 0.3)
                    : const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? const Color(0xFF059669) : const Color(0xFFBBF7D0),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.bedtime_outlined,
                    size: 16,
                    color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Sleep Protected: Reminders only run 8 AM – 8 PM.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
