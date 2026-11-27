import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/adherence_log.dart';
import '../models/medication.dart';
import '../services/theme_controller.dart';

/// Screen for Tab 2: "Today's Progress".
/// Displays an overview of today's medication adherence with live progress statistics,
/// categorized checklists (Remaining vs Completed vs Skipped), and the ability
/// to mark doses as taken or "X" them (skip/dismiss for today).
class TodaysProgressScreen extends StatefulWidget {
  const TodaysProgressScreen({super.key});

  @override
  State<TodaysProgressScreen> createState() => _TodaysProgressScreenState();
}

class _TodaysProgressScreenState extends State<TodaysProgressScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Medication> _medications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await _dbHelper.resetMedicationsForNewDay();
      final meds = await _dbHelper.getAllMedications();

      if (mounted) {
        setState(() {
          _medications = meds;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  int get _totalCount => _medications.length;
  int get _takenCount => _medications.where((m) => m.isTaken).length;
  int get _remainingCount => _medications.where((m) => !m.isTaken).length;

  /// Handles marking dose as taken or untaken
  Future<void> _handleToggleTaken(Medication med) async {
    if (med.isCourseFinished && med.isTaken) return;
    final willBeTaken = !med.isTaken;
    final today = Medication.todayDateKey();
    final int? updatedRemaining = med.remainingDoses != null
        ? (willBeTaken
            ? (med.remainingDoses! - 1).clamp(0, 99999)
            : med.remainingDoses! + 1)
        : null;

    final updated = med.copyWith(
      isTaken: willBeTaken,
      lastTakenDate: willBeTaken ? today : null,
      clearLastTakenDate: !willBeTaken,
      remainingDoses: updatedRemaining,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      isSynced: false,
    );

    await _dbHelper.updateMedication(updated);
    final now = DateTime.now().millisecondsSinceEpoch;
    await _dbHelper.insertAdherenceLog(
      AdherenceLog(
        medicationId: med.id,
        medicationName: med.name,
        action: willBeTaken ? 'taken' : 'un-taken',
        timestamp: now,
        scheduledTime: med.scheduledTime,
      ),
    );

    await _loadData();

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: willBeTaken ? const Color(0xFF15803D) : const Color(0xFF0F172A),
        content: Text(
          willBeTaken ? '✔ ${med.name} marked as taken' : '↩ ${med.name} marked as not taken',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Handles "X"-ing a medication (skipping / dismissing for today)
  Future<void> _handleSkip(Medication med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFDC2626), width: 2),
        ),
        title: Row(
          children: [
            const Icon(Icons.cancel_outlined, color: Color(0xFFDC2626), size: 26),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Skip Dose Today?',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          'Do you want to dismiss / skip ${med.name} (${med.dosage}) for today\'s progress?',
          style: const TextStyle(fontSize: 14.5, color: Color(0xFF334155), height: 1.3),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF94A3B8), width: 1.5),
            ),
            child: const Text('CANCEL', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('YES, SKIP (X)', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final today = Medication.todayDateKey();
    await _dbHelper.updateMedication(
      med.copyWith(
        isTaken: true,
        lastTakenDate: today,
        updatedAt: now,
        isSynced: false,
      ),
    );
    await _dbHelper.insertAdherenceLog(
      AdherenceLog(
        medicationId: med.id,
        medicationName: med.name,
        action: 'skipped',
        timestamp: now,
        scheduledTime: med.scheduledTime,
      ),
    );

    await _loadData();

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF475569),
        content: Text(
          '⏭ ${med.name} dose skipped for today.',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = ThemeController.instance.palette;
    final progress = _totalCount == 0 ? 0.0 : _takenCount / _totalCount;
    final remainingMeds = _medications.where((m) => !m.isTaken).toList();
    final completedMeds = _medications.where((m) => m.isTaken).toList();

    return Scaffold(
      backgroundColor: palette.scaffoldBg(isDark),
      appBar: AppBar(
        backgroundColor: palette.appBarBg(isDark),
        foregroundColor: palette.appBarFg(isDark),
        elevation: 1,
        toolbarHeight: 62,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Progress",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
                color: palette.appBarFg(isDark),
              ),
            ),
            Text(
              'Daily Adherence & Dosing Checklist',
              style: TextStyle(
                fontSize: 12,
                color: palette.appBarSubtitle(isDark),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: palette.appBarFg(isDark)),
            tooltip: 'Refresh Progress',
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(color: palette.primary(isDark)),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Main Progress Hero Card
                    _buildHeroProgressCard(progress, isDark, palette),
                    const SizedBox(height: 14),

                    // Quick Stats Row
                    _buildStatsRow(isDark, palette),
                    const SizedBox(height: 16),

                    // Section 1: Remaining for Today
                    _buildSectionHeader(
                      title: 'REMAINING FOR TODAY',
                      count: remainingMeds.length,
                      color: palette.primary(isDark),
                      icon: Icons.pending_actions_rounded,
                    ),
                    const SizedBox(height: 8),

                    if (remainingMeds.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surfaceCard(isDark),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.border(isDark), width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.stars_rounded, color: Color(0xFF50B99B), size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _totalCount == 0
                                    ? 'No medications scheduled today.'
                                    : 'Great job! You have completed all scheduled medications today.',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: palette.textPrimary(isDark),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...remainingMeds.map((med) => _buildProgressMedCard(med, isCompleted: false)),

                    const SizedBox(height: 18),

                    // Section 2: Completed Doses
                    _buildSectionHeader(
                      title: 'COMPLETED DOSES',
                      count: completedMeds.length,
                      color: const Color(0xFF50B99B),
                      icon: Icons.check_circle_rounded,
                    ),
                    const SizedBox(height: 8),

                    if (completedMeds.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surfaceCard(isDark),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.border(isDark), width: 1.5),
                        ),
                        child: Text(
                          'No doses taken yet today. Tap "MARK TAKEN" above when you take a medicine.',
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textSecondary(isDark),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      ...completedMeds.map((med) => _buildProgressMedCard(med, isCompleted: true)),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeroProgressCard(double progress, bool isDark, AppThemePalette palette) {
    final percentage = (progress * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.progressCardBg(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border(isDark), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.today_rounded,
                    color: isDark ? palette.primary(true) : Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'DAILY ADHERENCE',
                    style: TextStyle(
                      color: isDark ? palette.primary(true) : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: percentage == 100
                      ? const Color(0xFF50B99B)
                      : Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 14,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage == 100
                    ? const Color(0xFF76C8B1)
                    : (isDark ? palette.primary(true) : Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_takenCount of $_totalCount Taken Today',
                style: TextStyle(
                  color: palette.progressCardFg(isDark),
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              Text(
                '${_totalCount - _takenCount} Remaining',
                style: TextStyle(
                  color: palette.progressCardSubtext(isDark),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isDark, AppThemePalette palette) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: palette.surfaceCard(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.border(isDark), width: 1.5),
            ),
            child: Column(
              children: [
                Text(
                  '$_totalCount',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: palette.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Scheduled',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1D362F) : const Color(0xFFE5F6F0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF29473E) : const Color(0xFF76C8B1),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '$_takenCount',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: isDark ? const Color(0xFF76C8B1) : const Color(0xFF3D927A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Completed',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF76C8B1) : const Color(0xFF3D927A),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: palette.accentSoft(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.border(isDark), width: 1.5),
            ),
            child: Column(
              children: [
                Text(
                  '$_remainingCount',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: palette.primary(isDark),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'To Take',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: palette.primary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressMedCard(Medication med, {required bool isCompleted}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = ThemeController.instance.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.surfaceCard(isDark),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF50B99B)
              : (med.isHighRisk ? const Color(0xFFDC244B) : palette.border(isDark)),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Indicator icon
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFFE5F6F0)
                  : (med.isHighRisk ? const Color(0xFFFEE2E2) : palette.accentSoft(isDark)),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check_rounded : Icons.medication_rounded,
              size: 18,
              color: isCompleted
                  ? const Color(0xFF419E83)
                  : (med.isHighRisk ? const Color(0xFFDC244B) : palette.primary(isDark)),
            ),
          ),
          const SizedBox(width: 10),

          // Name, dosage, and time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary(isDark),
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  runSpacing: 3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      med.dosage,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.primary(isDark),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: palette.accentSoft(isDark),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: palette.border(isDark), width: 1),
                      ),
                      child: Text(
                        med.scheduledTime,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Primary Action Button (Mark Taken / Undo)
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: () => _handleToggleTaken(med),
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted ? const Color(0xFF50B99B) : palette.primary(isDark),
                foregroundColor: isCompleted ? Colors.white : palette.onPrimary(isDark),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                isCompleted ? 'TAKEN ✔' : 'TAKE',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
              ),
            ),
          ),

          // "X" Option button for today's progress (Skip / Dismiss)
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => _handleSkip(med),
            icon: const Icon(Icons.close_rounded, size: 20),
            color: const Color(0xFFDC244B),
            tooltip: 'X (Skip / Dismiss for Today)',
            splashRadius: 18,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}
