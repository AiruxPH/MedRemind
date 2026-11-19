import 'dart:async';
import 'package:flutter/material.dart';
import '../data/maintenance_medications.dart';
import '../database/database_helper.dart';
import '../models/adherence_log.dart';
import '../models/medication.dart';
import '../services/notification_service.dart';
import '../services/theme_controller.dart';
import '../widgets/adherence_history_modal.dart';
import '../widgets/medication_card.dart';
import '../widgets/settings_modal.dart';

/// High-Contrast, Senior-Friendly Medication Dashboard UI Screen.
/// Fetches, updates, inserts, and deletes medication records directly via
/// local SQLite storage using [DatabaseHelper].
class MedicationDashboardScreen extends StatefulWidget {
  const MedicationDashboardScreen({super.key});

  @override
  State<MedicationDashboardScreen> createState() =>
      _MedicationDashboardScreenState();
}

enum MedicationFilter { all, remaining, taken, highRisk }

class _MedicationDashboardScreenState extends State<MedicationDashboardScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Medication> _medications = [];
  bool _isLoading = true;
  MedicationFilter _currentFilter = MedicationFilter.all;
  String _notificationMode = 'sound'; // 'sound' vs 'vibrate_only'

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showProgressCard = true;
  bool _isSyncSuccessExpanded = false;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _syncTimer?.cancel();
    super.dispose();
  }

  /// Fetches medication checklist directly from the local SQLite database.
  /// Automatically cleans any built-in mock medications so the user tests their own schedules.
  Future<void> _loadMedications() async {
    setState(() => _isLoading = true);

    try {
      // Clean built-in mock medications so user starts completely clean
      await _dbHelper.cleanMockMedications();

      // Fetch fresh records from SQLite table
      final list = await _dbHelper.getAllMedications();
      final mode = await _dbHelper.getNotificationMode();

      if (mounted) {
        setState(() {
          _medications = list;
          _notificationMode = mode;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text(
              'Failed to load medications: $e',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }
    }
  }

  int get _takenCount => _medications.where((m) => m.isTaken).length;
  int get _totalCount => _medications.length;
  int get _highRiskCount => _medications.where((m) => m.isHighRisk).length;
  int get _unsyncedCount => _medications.where((m) => !m.isSynced).length;

  List<Medication> get _filteredMedications {
    List<Medication> list;
    switch (_currentFilter) {
      case MedicationFilter.all:
        list = _medications;
        break;
      case MedicationFilter.remaining:
        list = _medications.where((m) => !m.isTaken).toList();
        break;
      case MedicationFilter.taken:
        list = _medications.where((m) => m.isTaken).toList();
        break;
      case MedicationFilter.highRisk:
        list = _medications.where((m) => m.isHighRisk).toList();
        break;
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((m) {
        return m.name.toLowerCase().contains(q) ||
            m.dosage.toLowerCase().contains(q) ||
            m.instructions.toLowerCase().contains(q) ||
            m.category.toLowerCase().contains(q);
      }).toList();
    }

    return list;
  }

  /// Handles checklist toggle and updates the record directly in SQLite.
  /// Automatically sets `updatedAt` to current timestamp and `isSynced` to false.
  Future<void> _handleToggleTaken(Medication med) async {
    final willBeTaken = !med.isTaken;

    if (willBeTaken) {
      if (med.isHighRisk) {
        // High-risk critical overdose verification
        final confirmed = await _showHighRiskSafetyDialog(med);
        if (confirmed != true) return;
      } else {
        // Double-dose confirmation dialog for all medications to prevent accidental double intake
        final confirmed = await _showDoubleDoseConfirmationDialog(med);
        if (confirmed != true) return;
      }
    }

    final updatedMed = med.copyWith(
      isTaken: willBeTaken,
      // Note: _dbHelper.updateMedication will also automatically enforce
      // updatedAt to current Unix timestamp and isSynced to false!
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      isSynced: false,
    );

    // Persist mutation directly to SQLite database
    await _dbHelper.updateMedication(updatedMed);

    // Record in Adherence History Log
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

    // Refresh from SQLite to ensure UI is 100% synchronized with local storage
    await _loadMedications();

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: willBeTaken ? const Color(0xFF15803D) : const Color(0xFF0F172A),
        duration: const Duration(seconds: 4),
        content: Row(
          children: [
            Expanded(
              child: Text(
                willBeTaken
                    ? 'âœ” ${med.name} taken'
                    : 'â†© ${med.name} not taken',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            if (willBeTaken) ...[
              InkWell(
                onTap: () async {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  await _dbHelper.incrementHydrationGlasses(amount: 1);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: const Color(0xFF0284C7),
                        duration: const Duration(seconds: 2),
                        content: const Row(
                          children: [
                            Icon(Icons.water_drop_rounded, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'ðŸ’§ 1 Glass of water logged with dose!',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.water_drop_rounded, size: 14, color: Colors.white),
                      SizedBox(width: 3),
                      Text(
                        '+1 WATER',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ],
        ),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.amberAccent,
          onPressed: () async {
            final reverted = med.copyWith(
              isTaken: !willBeTaken,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              isSynced: false,
            );
            await _dbHelper.updateMedication(reverted);
            await _loadMedications();
          },
        ),
      ),
    );
  }

  /// Handles logging taking another dose in the next day for repeating/daily medications
  Future<void> _handleTookNextDay(Medication med) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _dbHelper.insertAdherenceLog(
      AdherenceLog(
        medicationId: med.id,
        medicationName: med.name,
        action: 'taken_next_day',
        timestamp: now,
        scheduledTime: med.scheduledTime,
      ),
    );
    // Ensure alarm for next day is scheduled
    await NotificationService.instance.scheduleMedicationAlarm(med);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0284C7),
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(Icons.event_available_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'âœ” Next day dose logged for ${med.name}! Alarm scheduled for tomorrow.',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
    await _loadMedications();
  }

  /// Handles snoozing a medication reminder by 10 minutes
  Future<void> _handleSnooze(Medication med) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await NotificationService.instance.snoozeMedication(med, minutes: 10);
    await _dbHelper.insertAdherenceLog(
      AdherenceLog(
        medicationId: med.id,
        medicationName: med.name,
        action: 'snoozed',
        timestamp: now,
        scheduledTime: med.scheduledTime,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFFD97706),
        content: Text(
          'â° ${med.name} snoozed for 10 minutes.',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  /// Handles skipping a medication dose
  Future<void> _handleSkip(Medication med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Skip Dose?'),
        content: Text('Are you sure you want to skip ${med.name} for today?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF64748B), foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('SKIP DOSE'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    await NotificationService.instance.cancelMedicationAlarm(med.id);
    await _dbHelper.insertAdherenceLog(
      AdherenceLog(
        medicationId: med.id,
        medicationName: med.name,
        action: 'skipped',
        timestamp: now,
        scheduledTime: med.scheduledTime,
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF475569),
        content: Text(
          'â­ ${med.name} dose marked as skipped.',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  /// Senior-friendly Double-Dose Confirmation Dialog for standard medications
  Future<bool?> _showDoubleDoseConfirmationDialog(Medication med) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF0F172A), width: 2.5),
          ),
          backgroundColor: Colors.white,
          titlePadding: EdgeInsets.zero,
          title: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 28),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Confirm Dose Taken',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to mark:',
                style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 6),
              Text(
                med.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dosage: ${med.dosage}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0284C7),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF334155)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Prevents accidental double-dosing. Only confirm if you have swallowed this dose.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155),
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF64748B), width: 2),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text(
                'NOT YET',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF334155),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text(
                'YES, TAKEN',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// High-contrast safety verification dialog for high-risk medications
  Future<bool?> _showHighRiskSafetyDialog(Medication med) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFDC2626), width: 3),
          ),
          backgroundColor: Colors.white,
          titlePadding: EdgeInsets.zero,
          title: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFFDC2626),
              borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
            ),
            child: Row(
              children: const [
                Icon(Icons.warning_amber_rounded, color: Colors.white, size: 32),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'High-Risk Drug Check',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You are marking:',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 4),
              Text(
                med.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF87171), width: 1.5),
                ),
                child: Text(
                  med.overdoseWarning,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF991B1B),
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Please double check: Have you confirmed this is your EXACT prescribed dose and interval?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF64748B), width: 2),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF334155),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text(
                'CONFIRM DOSE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Displays senior-friendly centered modal popup to insert a new medication into SQLite.
  /// Automatically sets `updatedAt` to current timestamp and `isSynced` to false.
  Future<void> _showAddMedicationDialog() async {
    final nameController = TextEditingController();
    final dosageAmountController = TextEditingController();
    final dosageUnitController = TextEditingController(text: 'mg');
    final instructionController = TextEditingController();
    final emergencySafetyInfoController = TextEditingController();

    // Delivery Form: 'Tablet', 'Inhaler', 'Skin Patch', 'Injection', 'Liquid Drops'
    String selectedMedicineType = 'Tablet';

    // Schedule Type: 'daily' (Every 1 Day), 'time' (Alarm Clock Time), 'interval' (Every X Hours)
    String scheduleType = 'daily';
    int selectedIntervalHours = 8;
    TimeOfDay selectedSpecificTime = const TimeOfDay(hour: 8, minute: 0);

    // Collapsible Schedule section, open by default
    bool isScheduleExpanded = true;

    List<MedicineSuggestion> liveSuggestions = [];
    bool isSuggestionSelected = false;

    // Helper to separate dosage quantity and unit
    void parsePresetDosage(String rawDosage) {
      final trimmed = rawDosage.trim();
      final match = RegExp(r'^([\d\.\-]+)\s*(.*)$').firstMatch(trimmed);
      if (match != null) {
        dosageAmountController.text = match.group(1)!;
        dosageUnitController.text = match.group(2)!.trim();
      } else {
        dosageAmountController.text = trimmed;
        dosageUnitController.text = '';
      }
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setModalState) {
            String formatClockTime(TimeOfDay t) {
              final hourOfPeriod = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
              final minute = t.minute.toString().padLeft(2, '0');
              final period = t.period == DayPeriod.am ? 'AM' : 'PM';
              return '$hourOfPeriod:$minute $period';
            }

            final finalScheduleString = scheduleType == 'daily'
                ? 'Every 1 Day (${formatClockTime(selectedSpecificTime)})'
                : (scheduleType == 'interval'
                    ? 'Every $selectedIntervalHours Hours'
                    : formatClockTime(selectedSpecificTime));

            final isHighRiskDetected =
                detectEmergencySafetyWarning(nameController.text.trim()) != null;

            final currentDosageGuide = getDosageGuide(nameController.text.trim());

            void onDrugNameChanged(String val) {
              final autoWarning = detectEmergencySafetyWarning(val);
              setModalState(() {
                isSuggestionSelected = false;
                liveSuggestions = getLiveMedicineSuggestions(val);
                if (autoWarning != null && autoWarning.isNotEmpty) {
                  emergencySafetyInfoController.text = autoWarning;
                } else {
                  emergencySafetyInfoController.clear();
                }
              });
            }

            void selectSuggestion(MedicineSuggestion suggestion) {
              setModalState(() {
                isSuggestionSelected = true;
                liveSuggestions = [];
                nameController.text = suggestion.name;
                parsePresetDosage(suggestion.defaultDosage ?? '');
                instructionController.text = suggestion.defaultInstructions ?? '';
                selectedMedicineType = suggestion.category;
                if (suggestion.emergencySafetyInfo != null &&
                    suggestion.emergencySafetyInfo!.isNotEmpty) {
                  emergencySafetyInfoController.text = suggestion.emergencySafetyInfo!;
                } else {
                  final autoWarning = detectEmergencySafetyWarning(suggestion.name);
                  if (autoWarning != null && autoWarning.isNotEmpty) {
                    emergencySafetyInfoController.text = autoWarning;
                  } else {
                    emergencySafetyInfoController.clear();
                  }
                }

                final sched = suggestion.defaultSchedule;
                if (sched != null && sched.startsWith('Every 1 Day')) {
                  scheduleType = 'daily';
                } else if (sched != null && sched.startsWith('Every')) {
                  scheduleType = 'interval';
                  final match = RegExp(r'(\d+)').firstMatch(sched);
                  if (match != null) {
                    selectedIntervalHours = int.parse(match.group(1)!);
                  }
                } else {
                  scheduleType = 'time';
                }
              });
            }

            final isDark = Theme.of(ctx).brightness == Brightness.dark || ThemeController.instance.isDarkMode;
            final dialogBg = isDark ? const Color(0xFF1E293B) : Colors.white;
            final dialogBorder = isDark ? const Color(0xFF334155) : const Color(0xFF0F172A);
            final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
            final subtitleColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
            final fieldBg = isDark ? const Color(0xFF0F172A) : Colors.white;
            final fieldBorder = isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1);
            final fieldText = isDark ? Colors.white : const Color(0xFF0F172A);
            final fieldLabel = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
            final fieldHint = isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
            final chipBg = isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9);
            final chipBorder = isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1);
            final chipText = isDark ? Colors.white : const Color(0xFF0F172A);
            final containerBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
            final containerBorder = isDark ? const Color(0xFF334155) : const Color(0xFF94A3B8);
            final primaryBtnBg = isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A);

            return Dialog(
              backgroundColor: dialogBg,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: dialogBorder, width: 2.5),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.all(22.0),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header with Title and explicit Exit Button (X)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                'Add Medication',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: titleColor,
                                ),
                              ),
                            ),
                            // Direct Exit X Button
                            IconButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              icon: Icon(Icons.close_rounded, size: 28, color: titleColor),
                              tooltip: 'Close',
                              splashRadius: 24,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choose common maintenance medicines or type your own. Non-medicines are automatically blocked.',
                          style: TextStyle(
                            fontSize: 13,
                            color: subtitleColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Common Maintenance Medicines Quick-Select Presets
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.local_hospital_rounded, size: 16, color: Color(0xFF0284C7)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Common Maintenance Medicines (Tap to autofill):',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: titleColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: commonMaintenanceMedications.map((preset) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6.0),
                                    child: ActionChip(
                                      avatar: Icon(
                                        preset.isHighRisk
                                            ? Icons.warning_amber_rounded
                                            : (preset.category == 'Injection'
                                                ? Icons.vaccines_rounded
                                                : (preset.category == 'Inhaler'
                                                    ? Icons.air_rounded
                                                    : (preset.category == 'Skin Patch'
                                                        ? Icons.healing_rounded
                                                        : (preset.category == 'Liquid Drops'
                                                            ? Icons.water_drop_rounded
                                                            : Icons.medication_rounded)))),
                                        size: 16,
                                        color: preset.isHighRisk
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFF0284C7),
                                      ),
                                      label: Text(preset.name),
                                      backgroundColor: preset.isHighRisk
                                          ? (isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2))
                                          : chipBg,
                                      side: BorderSide(
                                        color: preset.isHighRisk
                                            ? const Color(0xFFDC2626)
                                            : chipBorder,
                                        width: 1.2,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: preset.isHighRisk
                                            ? (isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B))
                                            : chipText,
                                      ),
                                      onPressed: () {
                                        setModalState(() {
                                          isSuggestionSelected = true;
                                          liveSuggestions = [];
                                          nameController.text = preset.name;
                                          parsePresetDosage(preset.defaultDosage);
                                          instructionController.text = preset.defaultInstructions;
                                          selectedMedicineType = preset.category;
                                          if (preset.emergencySafetyInfo != null) {
                                            emergencySafetyInfoController.text =
                                                preset.emergencySafetyInfo!;
                                          } else {
                                            emergencySafetyInfoController.clear();
                                          }

                                          if (preset.defaultSchedule.startsWith('Every 1 Day')) {
                                            scheduleType = 'daily';
                                          } else if (preset.defaultSchedule.startsWith('Every')) {
                                            scheduleType = 'interval';
                                            final match = RegExp(r'(\d+)')
                                                .firstMatch(preset.defaultSchedule);
                                            if (match != null) {
                                              selectedIntervalHours =
                                                  int.parse(match.group(1)!);
                                            }
                                          } else {
                                            scheduleType = 'time';
                                          }
                                        });
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Medicine Type Selection with distinct signs/icons
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Medicine Type / Delivery Form:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  {'type': 'Tablet', 'icon': Icons.medication_rounded, 'label': 'Tablet / Pill'},
                                  {'type': 'Inhaler', 'icon': Icons.air_rounded, 'label': 'Inhaler'},
                                  {'type': 'Skin Patch', 'icon': Icons.healing_rounded, 'label': 'Skin Patch'},
                                  {'type': 'Injection', 'icon': Icons.vaccines_rounded, 'label': 'Injection'},
                                  {'type': 'Liquid Drops', 'icon': Icons.water_drop_rounded, 'label': 'Liquid Drops'},
                                ].map((mType) {
                                  final isSelected = selectedMedicineType == mType['type'];
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6.0),
                                    child: ChoiceChip(
                                      avatar: Icon(
                                        mType['icon'] as IconData,
                                        size: 16,
                                        color: isSelected ? Colors.white : chipText,
                                      ),
                                      label: Text(mType['label'] as String),
                                      selected: isSelected,
                                      selectedColor: isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A),
                                      backgroundColor: chipBg,
                                      side: BorderSide(
                                        color: isSelected
                                            ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A))
                                            : chipBorder,
                                        width: 1.5,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected ? Colors.white : chipText,
                                      ),
                                      onSelected: (val) {
                                        if (val) {
                                          setModalState(() {
                                            selectedMedicineType = mType['type'] as String;
                                            if (dosageAmountController.text.isEmpty) {
                                              if (selectedMedicineType == 'Inhaler') {
                                                dosageAmountController.text = '2';
                                                dosageUnitController.text = 'Puffs (90 mcg)';
                                              } else if (selectedMedicineType == 'Skin Patch') {
                                                dosageAmountController.text = '1';
                                                dosageUnitController.text = 'Patch / 24 Hours';
                                              } else if (selectedMedicineType == 'Injection') {
                                                dosageAmountController.text = '10';
                                                dosageUnitController.text = 'Units';
                                              } else if (selectedMedicineType == 'Liquid Drops') {
                                                dosageAmountController.text = '1-2';
                                                dosageUnitController.text = 'Drops';
                                              } else {
                                                dosageAmountController.text = '1';
                                                dosageUnitController.text = 'Tablet (500mg)';
                                              }
                                            }
                                          });
                                        }
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Medication Name with High-Risk RED BORDER, Multiline Expansion & Help Tooltip
                        TextField(
                          controller: nameController,
                          onChanged: onDrugNameChanged,
                          minLines: 1,
                          maxLines: 3,
                          keyboardType: TextInputType.multiline,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isHighRiskDetected
                                ? (isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B))
                                : fieldText,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Medication Name (e.g. Painkillers, Cetirizine, Amlodipine)',
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isHighRiskDetected ? const Color(0xFFDC2626) : fieldLabel,
                            ),
                            hintStyle: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: fieldHint,
                            ),
                            suffixIcon: Tooltip(
                              message: 'Enter the exact name of your medicine (e.g. Amlodipine, Paracetamol, Insulin).',
                              child: Icon(
                                Icons.help_outline_rounded,
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFF64748B),
                                size: 20,
                              ),
                            ),
                            filled: true,
                            fillColor: isHighRiskDetected
                                ? (isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2))
                                : fieldBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : fieldBorder,
                                width: isHighRiskDetected ? 2.5 : 2.0,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : fieldBorder,
                                width: isHighRiskDetected ? 2.5 : 1.8,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: isHighRiskDetected
                                    ? const Color(0xFFDC2626)
                                    : (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A)),
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),

                        // LIVE PREDICTIVE MEDICATION SUGGESTIONS (Disappears upon selection)
                        if (!isSuggestionSelected && liveSuggestions.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: containerBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF0284C7),
                                width: 2.0,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x18000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.search_rounded, size: 16, color: Color(0xFF0284C7)),
                                      const SizedBox(width: 6),
                                      const Expanded(
                                        child: Text(
                                          'Medication Suggestions (Tap to choose):',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0284C7),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${liveSuggestions.length} found',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: subtitleColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(height: 1, thickness: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                ...liveSuggestions.map((suggestion) {
                                  final iconData = suggestion.isHighRisk
                                      ? Icons.warning_amber_rounded
                                      : (suggestion.category == 'Injection'
                                          ? Icons.vaccines_rounded
                                          : (suggestion.category == 'Inhaler'
                                              ? Icons.air_rounded
                                              : (suggestion.category == 'Skin Patch'
                                                  ? Icons.healing_rounded
                                                  : (suggestion.category == 'Liquid Drops'
                                                      ? Icons.water_drop_rounded
                                                      : Icons.medication_rounded))));
                                  final iconColor = suggestion.isHighRisk
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF0284C7);

                                  return InkWell(
                                    key: Key('live_suggestion_${suggestion.name}'),
                                    onTap: () => selectSuggestion(suggestion),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      child: Row(
                                        children: [
                                          Icon(iconData, size: 20, color: iconColor),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        suggestion.name,
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w800,
                                                          color: suggestion.isHighRisk
                                                              ? const Color(0xFFEF4444)
                                                              : fieldText,
                                                        ),
                                                      ),
                                                    ),
                                                    if (suggestion.isHighRisk) ...[
                                                      const SizedBox(width: 6),
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                        decoration: BoxDecoration(
                                                          color: const Color(0xFFFEE2E2),
                                                          borderRadius: BorderRadius.circular(4),
                                                          border: Border.all(color: const Color(0xFFDC2626), width: 1),
                                                        ),
                                                        child: const Text(
                                                          'HIGH-ALERT',
                                                          style: TextStyle(
                                                            fontSize: 9,
                                                            fontWeight: FontWeight.w900,
                                                            color: Color(0xFFDC2626),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  suggestion.subtitle != null
                                                      ? '${suggestion.subtitle} • ${suggestion.category} (${suggestion.defaultDosage ?? ""})'
                                                      : '${suggestion.category} • ${suggestion.defaultDosage ?? ""}',
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: subtitleColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF94A3B8)),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),

                        // Numerical Dosage + Flexible Medicine Form Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: TextField(
                                controller: dosageAmountController,
                                minLines: 1,
                                maxLines: 2,
                                keyboardType: TextInputType.text,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: fieldText),
                                decoration: InputDecoration(
                                  labelText: 'Dosage Amount',
                                  hintText: 'e.g. 500, 10, 1',
                                  labelStyle: TextStyle(fontWeight: FontWeight.w700, color: fieldLabel),
                                  hintStyle: TextStyle(fontWeight: FontWeight.w600, color: fieldHint),
                                  filled: true,
                                  fillColor: fieldBg,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: fieldBorder, width: 2),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: fieldBorder, width: 1.8),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                                      width: 2.2,
                                    ),
                                  ),
                                  suffixIcon: const Tooltip(
                                    message: 'Enter the numeric quantity or strength (e.g. 500, 10, 1).',
                                    child: Icon(Icons.help_outline_rounded, color: Color(0xFF64748B), size: 20),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 5,
                              child: TextField(
                                controller: dosageUnitController,
                                minLines: 1,
                                maxLines: 2,
                                keyboardType: TextInputType.text,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: fieldText),
                                decoration: InputDecoration(
                                  labelText: 'Medicine Unit/Form',
                                  hintText: 'e.g. mg, ml, Units',
                                  labelStyle: TextStyle(fontWeight: FontWeight.w700, color: fieldLabel),
                                  hintStyle: TextStyle(fontWeight: FontWeight.w600, color: fieldHint),
                                  filled: true,
                                  fillColor: fieldBg,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: fieldBorder, width: 2),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: fieldBorder, width: 1.8),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                                      width: 2.2,
                                    ),
                                  ),
                                  suffixIcon: const Tooltip(
                                    message: 'Specify dosage unit: mg, ml, mcg, Units, Puffs, Tablets, Drops, etc.',
                                    child: Icon(Icons.help_outline_rounded, color: Color(0xFF64748B), size: 20),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Quick Unit Selector Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ['mg', 'mcg', 'ml', 'Units', 'Puffs', 'Tablets', 'Drops', 'Patches'].map((u) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 6.0),
                                child: ActionChip(
                                  label: Text(u),
                                  padding: EdgeInsets.zero,
                                  labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: chipText),
                                  backgroundColor: chipBg,
                                  side: BorderSide(color: chipBorder, width: 1),
                                  onPressed: () {
                                    setModalState(() {
                                      dosageUnitController.text = u;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        // DOSAGE GUIDE BOX (With Red Border for High Risk Drugs like Insulin)
                        if (currentDosageGuide != null && currentDosageGuide.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isHighRiskDetected
                                  ? (isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2))
                                  : (isDark ? const Color(0xFF0C4A6E) : const Color(0xFFF0F9FF)),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFF0284C7),
                                width: isHighRiskDetected ? 2.2 : 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isHighRiskDetected
                                          ? Icons.health_and_safety_rounded
                                          : Icons.info_outline_rounded,
                                      size: 18,
                                      color: isHighRiskDetected
                                          ? const Color(0xFFDC2626)
                                          : const Color(0xFF0284C7),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        isHighRiskDetected
                                            ? 'HIGH-RISK DOSAGE & SAFETY GUIDE'
                                            : 'RECOMMENDED DOSAGE GUIDE',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: isHighRiskDetected
                                              ? (isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B))
                                              : (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1)),
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  currentDosageGuide,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isHighRiskDetected
                                        ? (isDark ? const Color(0xFFFEE2E2) : const Color(0xFF7F1D1D))
                                        : (isDark ? const Color(0xFFBAE6FD) : const Color(0xFF0C4A6E)),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 14),

                        // COLLAPSIBLE MEDICATION SCHEDULE SELECTOR (Opened by default)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: containerBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: containerBorder, width: 1.8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () {
                                  setModalState(() {
                                    isScheduleExpanded = !isScheduleExpanded;
                                  });
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Row(
                                  children: [
                                    Icon(Icons.alarm_rounded, size: 20, color: titleColor),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Medication Schedule',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: titleColor,
                                            ),
                                          ),
                                          Text(
                                            finalScheduleString,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0284C7),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Tooltip(
                                      message: 'Set recurring daily frequency, exact alarm time, or interval in hours.',
                                      child: Icon(Icons.help_outline_rounded, size: 20, color: Color(0xFF64748B)),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      isScheduleExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                                      color: titleColor,
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                              if (isScheduleExpanded) ...[
                                const SizedBox(height: 10),
                                // 3 Category Selector Tabs
                                Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => setModalState(() => scheduleType = 'daily'),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                          decoration: BoxDecoration(
                                            color: scheduleType == 'daily'
                                                ? (isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A))
                                                : (isDark ? const Color(0xFF1E293B) : Colors.white),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: scheduleType == 'daily'
                                                  ? (isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A))
                                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Text(
                                            'Every 1 Day',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: scheduleType == 'daily'
                                                  ? Colors.white
                                                  : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => setModalState(() => scheduleType = 'time'),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                          decoration: BoxDecoration(
                                            color: scheduleType == 'time'
                                                ? (isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A))
                                                : (isDark ? const Color(0xFF1E293B) : Colors.white),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: scheduleType == 'time'
                                                  ? (isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A))
                                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Text(
                                            'Alarm Time',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: scheduleType == 'time'
                                                  ? Colors.white
                                                  : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => setModalState(() => scheduleType = 'interval'),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                          decoration: BoxDecoration(
                                            color: scheduleType == 'interval'
                                                ? (isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A))
                                                : (isDark ? const Color(0xFF1E293B) : Colors.white),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: scheduleType == 'interval'
                                                  ? (isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A))
                                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Text(
                                            'Every X Hours',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: scheduleType == 'interval'
                                                  ? Colors.white
                                                  : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                if (scheduleType == 'daily') ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFBFDBFE)),
                                    ),
                                    child: Text(
                                      'Repeats once daily every 1 day (e.g. Benadryl, Cetirizine, daily vitamins). Has next-day dose button.',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1E40AF),
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () async {
                                      final picked = await showTimePicker(
                                        context: ctx,
                                        initialTime: selectedSpecificTime,
                                        helpText: 'SELECT DAILY ALARM TIME',
                                      );
                                      if (picked != null) {
                                        setModalState(() {
                                          selectedSpecificTime = picked;
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isDark ? const Color(0xFF334155) : const Color(0xFF0F172A),
                                          width: 1.8,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Daily Alarm Time:',
                                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: titleColor),
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.access_time_filled, size: 18, color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A)),
                                              const SizedBox(width: 6),
                                              Text(
                                                formatClockTime(selectedSpecificTime),
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w900,
                                                  color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ] else if (scheduleType == 'time') ...[
                                  // Exact Alarm Time Picker
                                  InkWell(
                                    onTap: () async {
                                      final picked = await showTimePicker(
                                        context: ctx,
                                        initialTime: selectedSpecificTime,
                                        helpText: 'SELECT ALARM TIME',
                                      );
                                      if (picked != null) {
                                        setModalState(() {
                                          selectedSpecificTime = picked;
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isDark ? const Color(0xFF334155) : const Color(0xFF0F172A),
                                          width: 1.8,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Alarm Clock Time:',
                                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor),
                                          ),
                                          Row(
                                            children: [
                                              Icon(Icons.access_time_filled, size: 18, color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A)),
                                              const SizedBox(width: 6),
                                              Text(
                                                formatClockTime(selectedSpecificTime),
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w900,
                                                  color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  // Interval Options: Every 2h, 4h, 6h, 8h, 12h
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [2, 4, 6, 8, 12].map((hours) {
                                      final isSelected = selectedIntervalHours == hours;
                                      return ChoiceChip(
                                        label: Text('Every $hours Hours'),
                                        selected: isSelected,
                                        onSelected: (val) {
                                          if (val) {
                                            setModalState(() => selectedIntervalHours = hours);
                                          }
                                        },
                                        selectedColor: isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A),
                                        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                        side: BorderSide(
                                          color: isSelected
                                              ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A))
                                              : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                                        ),
                                        labelStyle: TextStyle(
                                          color: isSelected ? Colors.white : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF0F172A)),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Multiline Expandable Instructions with Help Tooltip
                        TextField(
                          controller: instructionController,
                          minLines: 2,
                          maxLines: 5,
                          keyboardType: TextInputType.multiline,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: fieldText),
                          decoration: InputDecoration(
                            labelText: 'Instructions (e.g. Take with warm water after food)',
                            labelStyle: TextStyle(fontWeight: FontWeight.w700, color: fieldLabel),
                            hintStyle: TextStyle(fontWeight: FontWeight.w600, color: fieldHint),
                            filled: true,
                            fillColor: fieldBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: fieldBorder, width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: fieldBorder, width: 1.8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A),
                                width: 2.2,
                              ),
                            ),
                            suffixIcon: const Tooltip(
                              message: 'Special instructions: e.g. take with food, drink water, or take at bedtime.',
                              child: Icon(Icons.help_outline_rounded, color: Color(0xFF64748B), size: 20),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // EMERGENCY SAFETY & OVERDOSE WARNING SECTION
                        if (isHighRiskDetected) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFDC2626), width: 1.5),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'HIGH-RISK DRUG: Emergency overdose safety warning automatically populated.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        // Multiline Expandable Emergency Safety Info with Help Tooltip
                        TextField(
                          controller: emergencySafetyInfoController,
                          minLines: 2,
                          maxLines: 5,
                          keyboardType: TextInputType.multiline,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isHighRiskDetected
                                ? (isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B))
                                : fieldText,
                          ),
                          decoration: InputDecoration(
                            labelText: isHighRiskDetected
                                ? '⚠️ Emergency Safety Info / Overdose Warning'
                                : 'Emergency Safety Info (Optional)',
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isHighRiskDetected ? const Color(0xFFDC2626) : fieldLabel,
                            ),
                            hintStyle: TextStyle(fontWeight: FontWeight.w600, color: fieldHint),
                            suffixIcon: Tooltip(
                              message: 'Critical safety information, maximum safe daily limit, or overdose warning signs.',
                              child: Icon(
                                Icons.help_outline_rounded,
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFF64748B),
                                size: 20,
                              ),
                            ),
                            filled: true,
                            fillColor: isHighRiskDetected
                                ? (isDark ? const Color(0xFF450A0A) : const Color(0xFFFFF1F2))
                                : fieldBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : fieldBorder,
                                width: 2,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : fieldBorder,
                                width: 1.8,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: isHighRiskDetected
                                    ? const Color(0xFFDC2626)
                                    : (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0F172A)),
                                width: 2.2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () async {
                              final name = nameController.text.trim();
                              if (name.isEmpty) return;

                              // NON-MEDICINE VALIDATION: Block non-medicines and alert user
                              final validation = validateMedicineName(name);
                              if (!validation.isValid) {
                                await showDialog<void>(
                                  context: ctx,
                                  builder: (alertCtx) => AlertDialog(
                                    backgroundColor: dialogBg,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      side: const BorderSide(color: Color(0xFFDC2626), width: 2),
                                    ),
                                    title: Row(
                                      children: [
                                        const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 28),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Not a Medicine',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              color: titleColor,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    content: Text(
                                      validation.errorMessage ??
                                          '"$name" is not recognized as a medicine or pharmaceutical product. MedRemind is exclusively for medications, inhalers, patches, injections, and medical drops.\n\nPlease enter a recognized medication name.',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                                        height: 1.4,
                                      ),
                                    ),
                                    actions: [
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: primaryBtnBg,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        onPressed: () => Navigator.of(alertCtx).pop(),
                                        child: const Text('OK, EDIT NAME', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                );
                                return;
                              }

                              final safetyInfo = emergencySafetyInfoController.text.trim();
                              final amt = dosageAmountController.text.trim();
                              final unt = dosageUnitController.text.trim();
                              final combinedDose = amt.isEmpty
                                  ? (unt.isEmpty ? '1 Tablet' : unt)
                                  : (unt.isEmpty ? amt : '$amt $unt');

                              final newMed = Medication(
                                id: 'med_${DateTime.now().millisecondsSinceEpoch}',
                                name: name,
                                dosage: combinedDose,
                                scheduledTime: finalScheduleString,
                                instructions: instructionController.text.trim().isEmpty
                                    ? 'Take as prescribed.'
                                    : instructionController.text.trim(),
                                category: selectedMedicineType,
                                isTaken: false,
                                updatedAt: DateTime.now().millisecondsSinceEpoch,
                                isSynced: false,
                                emergencySafetyInfo: safetyInfo.isNotEmpty ? safetyInfo : null,
                                customWarning: safetyInfo.isNotEmpty ? safetyInfo : null,
                              );

                              await _dbHelper.insertMedication(newMed);
                              if (ctx.mounted) {
                                Navigator.of(ctx).pop();
                              }
                              await _loadMedications();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBtnBg,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text(
                              'SAVE TO LIST',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Simulates syncing offline changes by marking records as synced in SQLite
    /// Simulates syncing offline changes by marking records as synced in SQLite
  Future<void> _syncOfflineChanges() async {
    for (final med in _medications) {
      if (!med.isSynced) {
        await _dbHelper.markAsSynced(med.id);
      }
    }

    await _loadMedications();

    if (!mounted) return;

    setState(() {
      _isSyncSuccessExpanded = true;
    });

    _syncTimer?.cancel();
    _syncTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isSyncSuccessExpanded = false;
        });
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF15803D),
        duration: Duration(seconds: 3),
        content: Text(
          '✔ All records are up to date and backed up!',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  /// Logo-only Sync button that expands for 3 seconds when sync succeeds
  Widget _buildSyncButton() {
    return Tooltip(
      message: _isSyncSuccessExpanded
          ? 'Synced'
          : (_unsyncedCount > 0 ? 'Sync $_unsyncedCount offline changes' : 'All synced'),
      child: InkWell(
        onTap: _syncOfflineChanges,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(
            horizontal: _isSyncSuccessExpanded ? 10 : 8,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: _isSyncSuccessExpanded
                ? const Color(0xFF16A34A)
                : (_unsyncedCount > 0 ? const Color(0xFFD97706) : const Color(0xFF1E293B)),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isSyncSuccessExpanded ? const Color(0xFF86EFAC) : Colors.white24,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isSyncSuccessExpanded
                    ? Icons.check_circle_rounded
                    : (_unsyncedCount > 0 ? Icons.sync_rounded : Icons.cloud_done_rounded),
                color: Colors.white,
                size: 18,
              ),
              if (_isSyncSuccessExpanded) ...[
                const SizedBox(width: 5),
                const Text(
                  'Synced',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Hamburger Menu Drawer grouping Settings, Adherence History, Emergency Profile,
  /// Discreet Mode, and Test Notifications into a clean list.
  Widget _buildHamburgerDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0F172A),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFF1E293B), width: 1.5)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.medication_liquid_rounded, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MedRemind',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.4,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Offline Local Safe',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  ListTile(
                    leading: const Icon(Icons.settings_outlined, color: Color(0xFF38BDF8)),
                    title: const Text(
                      'Settings',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    subtitle: const Text(
                      'Theme & Font scaling',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      showDialog(
                        context: context,
                        builder: (ctx) => const SettingsModal(),
                      );
                    },
                  ),
                  const Divider(color: Color(0xFF1E293B), height: 1),
                  ListTile(
                    leading: const Icon(Icons.history_rounded, color: Color(0xFF38BDF8)),
                    title: const Text(
                      'Adherence History',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    subtitle: const Text(
                      'Dose logs and adherence records',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => const AdherenceHistoryModal(),
                      );
                    },
                  ),
                  const Divider(color: Color(0xFF1E293B), height: 1),
                  ListTile(
                    leading: Icon(
                      _notificationMode == 'vibrate_only' ? Icons.vibration_rounded : Icons.volume_up_rounded,
                      color: _notificationMode == 'vibrate_only' ? Colors.amberAccent : const Color(0xFF38BDF8),
                    ),
                    title: Text(
                      _notificationMode == 'vibrate_only' ? 'Discreet Mode (Active)' : 'Sound Mode (Active)',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    subtitle: Text(
                      _notificationMode == 'vibrate_only'
                          ? 'Silent repeating vibration'
                          : 'Audio chime + vibration enabled',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    trailing: Switch(
                      value: _notificationMode == 'sound',
                      activeThumbColor: const Color(0xFF38BDF8),
                      onChanged: (val) async {
                        final newMode = val ? 'sound' : 'vibrate_only';
                        await _dbHelper.setNotificationMode(newMode);
                        setState(() => _notificationMode = newMode);
                      },
                    ),
                  ),
                  const Divider(color: Color(0xFF1E293B), height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined, color: Color(0xFF38BDF8)),
                    title: const Text(
                      'Trigger Test Alert',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    subtitle: const Text(
                      'Verify notification sound and vibration',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    onTap: () async {
                      Navigator.of(context).pop();
                      await NotificationService.instance.showTestNotification();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text(_notificationMode == 'vibrate_only'
                              ? '📳 Test alert sent (Silent & Vibration pattern)!'
                              : '🔔 Test alert sent (Sound & Vibration)!'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(14),
              color: const Color(0xFF0B1120),
              child: const Text(
                'MedRemind • 100% Offline Local Storage',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// High-contrast Search Bar for current scheduled medications with Help Tooltip
  Widget _buildSearchBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _searchQuery.isNotEmpty
              ? const Color(0xFF0284C7)
              : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
          width: 1.8,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
        decoration: InputDecoration(
          hintText: 'Search scheduled medications...',
          hintStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
          ),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0284C7)),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchQuery.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.clear_rounded, size: 20, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                  tooltip: 'Clear Search',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
              Tooltip(
                message: 'Search your schedule by medication name, dosage, delivery form, or notes.',
                child: Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: Icon(Icons.help_outline_rounded, size: 20, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                ),
              ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = _totalCount == 0 ? 0.0 : _takenCount / _totalCount;
    final filtered = _filteredMedications;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildHamburgerDrawer(),
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 3,
        toolbarHeight: 62,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 26),
          tooltip: 'Menu',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MedRemind',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              'Offline Local Storage',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: _buildSyncButton(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMedicationDialog,
        backgroundColor: isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 28),
        label: const Text(
          'ADD MEDICATION',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF0F172A),
                strokeWidth: 4,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadMedications,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildSearchBar(),
                  ),
                  SliverToBoxAdapter(
                    child: _buildProgressSummaryCard(progress),
                  ),
                  if (_highRiskCount > 0)
                    SliverToBoxAdapter(
                      child: _buildHighRiskOverviewNotice(),
                    ),
                  SliverToBoxAdapter(
                    child: _buildFilterBar(),
                  ),
                  if (filtered.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.done_all_rounded,
                                size: 72,
                                color: Color(0xFF16A34A),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isNotEmpty
                                    ? 'No Medications Matching "$_searchQuery"'
                                    : 'No Medications in this View',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _searchQuery.isNotEmpty
                                    ? 'Check your search terms or tap clear to see all scheduled medications.'
                                    : 'Tap "+ ADD MEDICATION" below to add a reminder to your device.',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              if (_searchQuery.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0F172A),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  label: const Text('CLEAR SEARCH'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (itemContext, index) {
                            final med = filtered[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Dismissible(
                                key: ValueKey(med.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 24),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Icon(Icons.delete_forever, color: Colors.white, size: 30),
                                      SizedBox(width: 8),
                                      Text(
                                        'DELETE',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                confirmDismiss: (direction) async {
                                  return await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Delete Medication?'),
                                      content: Text('Are you sure you want to delete ${med.name}?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(ctx).pop(false),
                                          child: const Text('CANCEL'),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFFDC2626),
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => Navigator.of(ctx).pop(true),
                                          child: const Text('DELETE'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                onDismissed: (_) async {
                                  final deletedMed = med;
                                  await _dbHelper.deleteMedication(deletedMed.id);
                                  await _loadMedications();

                                  if (!mounted || !context.mounted) return;

                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      margin: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      backgroundColor: const Color(0xFF0F172A),
                                      duration: const Duration(seconds: 5),
                                      content: Text(
                                        'Deleted "${deletedMed.name}"',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      action: SnackBarAction(
                                        label: 'UNDO',
                                        textColor: Colors.amberAccent,
                                        onPressed: () async {
                                          await _dbHelper.insertMedication(deletedMed);
                                          await _loadMedications();
                                          if (!mounted || !context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                behavior: SnackBarBehavior.floating,
                                                margin: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                backgroundColor: const Color(0xFF15803D),
                                                duration: const Duration(seconds: 2),
                                                content: Text(
                                                  'Restored "${deletedMed.name}"',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            );
                                        },
                                      ),
                                    ),
                                  );

                                  if (!mounted || !context.mounted) return;

                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      margin: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      backgroundColor: const Color(0xFF0F172A),
                                      duration: const Duration(seconds: 5),
                                      content: Text(
                                        'Deleted "${deletedMed.name}"',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      action: SnackBarAction(
                                        label: 'UNDO',
                                        textColor: Colors.amberAccent,
                                        onPressed: () async {
                                          await _dbHelper.insertMedication(deletedMed);
                                          await _loadMedications();
                                          if (!mounted || !context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                behavior: SnackBarBehavior.floating,
                                                margin: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                backgroundColor: const Color(0xFF15803D),
                                                duration: const Duration(seconds: 2),
                                                content: Text(
                                                  'Restored "${deletedMed.name}"',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  );
                                },
                                child: MedicationCard(
                                  medication: med,
                                  onToggleTaken: () => _handleToggleTaken(med),
                                  onTookNextDay: () => _handleTookNextDay(med),
                                  onSnooze: () => _handleSnooze(med),
                                  onSkip: () => _handleSkip(med),
                                ),
                              ),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 80), // Spacing for FAB
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressSummaryCard(double progress) {
    if (!_showProgressCard) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
        child: Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            onTap: () => setState(() => _showProgressCard = true),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.show_chart_rounded, size: 14, color: Color(0xFF38BDF8)),
                  SizedBox(width: 4),
                  Text(
                    "Show Today's Progress",
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TODAY’S PROGRESS',
                style: TextStyle(
                  color: Color(0xFF38BDF8),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
              Row(
                children: [
                  Text(
                    '$_takenCount of $_totalCount Taken',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // "X" button to dismiss today's progress card
                  InkWell(
                    onTap: () => setState(() => _showProgressCard = false),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFF334155),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22C55E)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            progress == 1.0 && _totalCount > 0
                ? '🌟 All medications completed for today!'
                : '${(_totalCount - _takenCount)} medication${(_totalCount - _takenCount) == 1 ? '' : 's'} remaining today.',
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighRiskOverviewNotice() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDC2626), width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.crisis_alert_rounded,
            color: Color(0xFFDC2626),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'SAFETY NOTICE: $_highRiskCount High-Risk drug${_highRiskCount == 1 ? '' : 's'} (check warning labels below)',
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _buildFilterChip('All ($_totalCount)', MedicationFilter.all),
          const SizedBox(width: 6),
          _buildFilterChip('To Take (${_totalCount - _takenCount})', MedicationFilter.remaining),
          const SizedBox(width: 6),
          _buildFilterChip('Completed ($_takenCount)', MedicationFilter.taken),
          const SizedBox(width: 6),
          _buildFilterChip(
            '⚠️ High-Risk ($_highRiskCount)',
            MedicationFilter.highRisk,
            isWarningChip: true,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, MedicationFilter filter, {bool isWarningChip = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _currentFilter == filter;

    Color bg;
    Color border;
    Color text;

    if (isSelected) {
      if (isWarningChip) {
        bg = const Color(0xFFDC2626);
        border = const Color(0xFF991B1B);
        text = Colors.white;
      } else {
        bg = isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A);
        border = isDark ? const Color(0xFF38BDF8) : Colors.black;
        text = Colors.white;
      }
    } else {
      bg = isDark ? const Color(0xFF1E293B) : Colors.white;
      border = isWarningChip
          ? const Color(0xFFF87171)
          : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1));
      text = isWarningChip
          ? (isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C))
          : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155));
    }

    return InkWell(
      onTap: () {
        setState(() {
          _currentFilter = filter;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: text,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}