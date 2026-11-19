import 'package:flutter/material.dart';
import '../database/database_helper.dart';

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
            Text(
              count == 1 ? '+1 Glass (250 ml) logged!' : '+$count Glasses (500 ml) logged!',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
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

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 4,
        toolbarHeight: 70,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hydration',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              'Offline 8-Glass Daily Goal',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF0284C7),
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. TOP REMINDER CONTROLLER CARD
                    _buildReminderControllerCard(isDark),

                    const SizedBox(height: 18),

                    // 2. MASSIVE VISUAL COUNTER CARD
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                          width: 3.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                            blurRadius: 14,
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
                                  ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7))
                                  : (isDark ? const Color(0xFF0C4A6E) : const Color(0xFFE0F2FE)),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              goalMet ? 'DAILY GOAL REACHED! 🎉' : 'DAILY HYDRATION TARGET',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: goalMet
                                    ? (isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D))
                                    : (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7)),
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
                              color: goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                              letterSpacing: -2,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'of $_targetGlasses glasses completed',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : const Color(0xFF1E293B),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '$totalMl ml / $targetMl ml total volume',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // High Contrast Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 20,
                              backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                goalMet ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                              ),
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
                                      ? const Color(0xFF0284C7)
                                      : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9)),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDrank
                                        ? const Color(0xFF0369A1)
                                        : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                                    width: 2.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  color: isDrank
                                      ? Colors.white
                                      : (isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8)),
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
                          child: SizedBox(
                            height: 64,
                            child: ElevatedButton.icon(
                              onPressed: () => _addGlasses(1),
                              icon: const Icon(Icons.add_circle, size: 28),
                              label: const Text(
                                '+1 GLASS (250 ML)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0284C7),
                                foregroundColor: Colors.white,
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: const BorderSide(color: Color(0xFF0369A1), width: 2),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 64,
                            child: ElevatedButton.icon(
                              onPressed: () => _addGlasses(2),
                              icon: const Icon(Icons.local_drink_rounded, size: 24),
                              label: const Text(
                                '+2 BOTTLE',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0369A1),
                                foregroundColor: Colors.white,
                                elevation: 3,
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
                                foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
                                side: BorderSide(
                                  color: isDark ? const Color(0xFF475569) : const Color(0xFF64748B),
                                  width: 2,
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
                                foregroundColor: const Color(0xFFDC2626),
                                side: const BorderSide(color: Color(0xFFDC2626), width: 2),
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
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.save_rounded,
                            size: 20,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Saved on this device • No internet needed',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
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
  Widget _buildReminderControllerCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _remindersEnabled
              ? const Color(0xFF0284C7)
              : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
          width: 2,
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
                      ? (isDark ? const Color(0xFF0C4A6E) : const Color(0xFFE0F2FE))
                      : (isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.alarm_on_rounded,
                  size: 24,
                  color: _remindersEnabled
                      ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7))
                      : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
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
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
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
                            ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1))
                            : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _remindersEnabled,
                onChanged: _toggleReminders,
                activeTrackColor: const Color(0xFF0284C7),
              ),
            ],
          ),

          if (_remindersEnabled) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
            const SizedBox(height: 12),
            Text(
              'REMINDER INTERVAL:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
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
                              ? const Color(0xFF0284C7)
                              : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF0284C7)
                                : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                            width: 1.8,
                          ),
                        ),
                        child: Text(
                          'Every ${hours}h',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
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
