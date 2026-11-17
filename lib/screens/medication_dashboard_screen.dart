import 'package:flutter/material.dart';
import '../data/maintenance_medications.dart';
import '../database/database_helper.dart';
import '../models/adherence_log.dart';
import '../models/medication.dart';
import '../services/notification_service.dart';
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

  List<Medication> _medications = [];
  bool _isLoading = true;
  MedicationFilter _currentFilter = MedicationFilter.all;
  String _notificationMode = 'sound'; // 'sound' vs 'vibrate_only'

  @override
  void initState() {
    super.initState();
    _loadMedications();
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
    switch (_currentFilter) {
      case MedicationFilter.all:
        return _medications;
      case MedicationFilter.remaining:
        return _medications.where((m) => !m.isTaken).toList();
      case MedicationFilter.taken:
        return _medications.where((m) => m.isTaken).toList();
      case MedicationFilter.highRisk:
        return _medications.where((m) => m.isHighRisk).toList();
    }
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
                    ? '✔ ${med.name} taken'
                    : '↩ ${med.name} not taken',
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
                              '💧 1 Glass of water logged with dose!',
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
                '✔ Next day dose logged for ${med.name}! Alarm scheduled for tomorrow.',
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
          '⏰ ${med.name} snoozed for 10 minutes.',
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
          '⏭ ${med.name} dose marked as skipped.',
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
    final dosageController = TextEditingController();
    final instructionController = TextEditingController();
    final emergencySafetyInfoController = TextEditingController();

    // Delivery Form: 'Tablet', 'Inhaler', 'Skin Patch', 'Injection', 'Liquid Drops'
    String selectedMedicineType = 'Tablet';

    // Schedule Type: 'daily' (Every 1 Day), 'time' (Alarm Clock Time), 'interval' (Every X Hours)
    String scheduleType = 'daily';
    int selectedIntervalHours = 8;
    TimeOfDay selectedSpecificTime = const TimeOfDay(hour: 8, minute: 0);

    List<MedicineSuggestion> liveSuggestions = [];
    bool isSuggestionSelected = false;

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
                dosageController.text = suggestion.defaultDosage ?? '';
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

            void selectSuggestion(MedicineSuggestion suggestion) {
              setModalState(() {
                isSuggestionSelected = true;
                liveSuggestions = [];
                nameController.text = suggestion.name;
                dosageController.text = suggestion.defaultDosage;
                instructionController.text = suggestion.defaultInstructions;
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

                if (suggestion.defaultSchedule.startsWith('Every 1 Day')) {
                  scheduleType = 'daily';
                } else if (suggestion.defaultSchedule.startsWith('Every')) {
                  scheduleType = 'interval';
                  final match = RegExp(r'(\d+)').firstMatch(suggestion.defaultSchedule);
                  if (match != null) {
                    selectedIntervalHours = int.parse(match.group(1)!);
                  }
                } else {
                  scheduleType = 'time';
                }
              });
            }

            return Dialog(
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFF0F172A), width: 2.5),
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
                            const Expanded(
                              child: Text(
                                'Add Medication',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            // Direct Exit X Button
                            IconButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              icon: const Icon(Icons.close_rounded, size: 28, color: Color(0xFF0F172A)),
                              tooltip: 'Close',
                              splashRadius: 24,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Choose common maintenance medicines or type your own. Non-medicines are automatically blocked.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Common Maintenance Medicines Quick-Select Presets
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.local_hospital_rounded, size: 16, color: Color(0xFF0284C7)),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Common Maintenance Medicines (Tap to autofill):',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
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
                                          ? const Color(0xFFFEE2E2)
                                          : const Color(0xFFF1F5F9),
                                      side: BorderSide(
                                        color: preset.isHighRisk
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFFCBD5E1),
                                        width: 1.2,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: preset.isHighRisk
                                            ? const Color(0xFF991B1B)
                                            : const Color(0xFF0F172A),
                                      ),
                                      onPressed: () {
                                        setModalState(() {
                                          isSuggestionSelected = true;
                                          liveSuggestions = [];
                                          nameController.text = preset.name;
                                          dosageController.text = preset.defaultDosage;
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
                            const Text(
                              'Medicine Type / Delivery Form:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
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
                                        color: isSelected ? Colors.white : const Color(0xFF0F172A),
                                      ),
                                      label: Text(mType['label'] as String),
                                      selected: isSelected,
                                      selectedColor: const Color(0xFF0F172A),
                                      backgroundColor: const Color(0xFFF1F5F9),
                                      side: BorderSide(
                                        color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
                                        width: 1.5,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected ? Colors.white : const Color(0xFF0F172A),
                                      ),
                                      onSelected: (val) {
                                        if (val) {
                                          setModalState(() {
                                            selectedMedicineType = mType['type'] as String;
                                            if (dosageController.text.isEmpty) {
                                              if (selectedMedicineType == 'Inhaler') {
                                                dosageController.text = '2 Puffs (90 mcg)';
                                              } else if (selectedMedicineType == 'Skin Patch') {
                                                dosageController.text = '1 Patch / 24 Hours';
                                              } else if (selectedMedicineType == 'Injection') {
                                                dosageController.text = '10 Units';
                                              } else if (selectedMedicineType == 'Liquid Drops') {
                                                dosageController.text = '1-2 Drops';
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

                        // Medication Name with High-Risk RED BORDER
                        TextField(
                          controller: nameController,
                          onChanged: onDrugNameChanged,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            labelText: 'Medication Name (e.g. Painkillers, Cetirizine, Amlodipine)',
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
                            ),
                            filled: isHighRiskDetected,
                            fillColor: isHighRiskDetected ? const Color(0xFFFEF2F2) : Colors.white,
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
                                width: isHighRiskDetected ? 2.5 : 2.0,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFFCBD5E1),
                                width: isHighRiskDetected ? 2.5 : 1.8,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
                                width: isHighRiskDetected ? 2.8 : 2.2,
                              ),
                            ),
                          ),
                        ),

                        // LIVE PREDICTIVE MEDICATION SUGGESTIONS (Disappears upon selection)
                        if (!isSuggestionSelected && liveSuggestions.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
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
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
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
                                                              ? const Color(0xFFB91C1C)
                                                              : const Color(0xFF0F172A),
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
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF64748B),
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

                        TextField(
                          controller: dosageController,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            labelText: selectedMedicineType == 'Injection'
                                ? 'Dosage (e.g. 10 Units, 0.25 mg)'
                                : (selectedMedicineType == 'Inhaler'
                                    ? 'Dosage (e.g. 2 Puffs, 90 mcg)'
                                    : (selectedMedicineType == 'Skin Patch'
                                        ? 'Dosage (e.g. 1 Patch, 21 mg / 24h)'
                                        : (selectedMedicineType == 'Liquid Drops'
                                            ? 'Dosage (e.g. 1-2 Drops)'
                                            : 'Dosage (e.g. 1 Tablet, 500mg)'))),
                            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                            border: const OutlineInputBorder(borderSide: BorderSide(width: 2)),
                          ),
                        ),

                        // DOSAGE GUIDE BOX (With Red Border for High Risk Drugs like Insulin)
                        if (currentDosageGuide != null && currentDosageGuide.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isHighRiskDetected ? const Color(0xFFFEF2F2) : const Color(0xFFF0F9FF),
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
                                              ? const Color(0xFF991B1B)
                                              : const Color(0xFF0369A1),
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
                                        ? const Color(0xFF7F1D1D)
                                        : const Color(0xFF0C4A6E),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 14),

                        // REVISED SCHEDULE SELECTOR: 3 Options
                        // 1. Every 1 Day (Once Daily - e.g. Benadryl, Cetirizine)
                        // 2. Alarm Clock Time
                        // 3. Repeating Interval (Every X Hours)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF94A3B8), width: 1.8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.alarm_rounded, size: 20, color: Color(0xFF0F172A)),
                                  SizedBox(width: 8),
                                  Text(
                                    'Medication Schedule',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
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
                                          color: scheduleType == 'daily' ? const Color(0xFF0F172A) : Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: scheduleType == 'daily' ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          'Every 1 Day',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: scheduleType == 'daily' ? Colors.white : const Color(0xFF334155),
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
                                          color: scheduleType == 'time' ? const Color(0xFF0F172A) : Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: scheduleType == 'time' ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          'Alarm Time',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: scheduleType == 'time' ? Colors.white : const Color(0xFF334155),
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
                                          color: scheduleType == 'interval' ? const Color(0xFF0F172A) : Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: scheduleType == 'interval' ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          'Every X Hours',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: scheduleType == 'interval' ? Colors.white : const Color(0xFF334155),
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
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFBFDBFE)),
                                  ),
                                  child: const Text(
                                    'Repeats once daily every 1 day (e.g. Benadryl, Cetirizine, daily vitamins). Has next-day dose button.',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E40AF),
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
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFF0F172A), width: 1.8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'Daily Alarm Time:',
                                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.access_time_filled, size: 18, color: Color(0xFF0F172A)),
                                            const SizedBox(width: 6),
                                            Text(
                                              formatClockTime(selectedSpecificTime),
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w900,
                                                color: Color(0xFF0F172A),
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
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFF0F172A), width: 1.8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Alarm Clock Time:',
                                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.access_time_filled, size: 18, color: Color(0xFF0F172A)),
                                            const SizedBox(width: 6),
                                            Text(
                                              formatClockTime(selectedSpecificTime),
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                                color: Color(0xFF0F172A),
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
                                      selectedColor: const Color(0xFF0F172A),
                                      backgroundColor: Colors.white,
                                      labelStyle: TextStyle(
                                        color: isSelected ? Colors.white : const Color(0xFF0F172A),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: instructionController,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            labelText: 'Instructions (e.g. Take with warm water after food)',
                            labelStyle: TextStyle(fontWeight: FontWeight.w700),
                            border: OutlineInputBorder(borderSide: BorderSide(width: 2)),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // EMERGENCY SAFETY & OVERDOSE WARNING SECTION
                        if (isHighRiskDetected) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFDC2626), width: 1.5),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 20),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'HIGH-RISK DRUG: Emergency overdose safety warning automatically populated.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF991B1B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        TextField(
                          controller: emergencySafetyInfoController,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isHighRiskDetected ? const Color(0xFF991B1B) : const Color(0xFF0F172A),
                          ),
                          decoration: InputDecoration(
                            labelText: isHighRiskDetected
                                ? '⚠️ Emergency Safety Info / Overdose Warning'
                                : 'Emergency Safety Info (Optional)',
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFF334155),
                            ),
                            filled: isHighRiskDetected,
                            fillColor: isHighRiskDetected ? const Color(0xFFFFF1F2) : Colors.white,
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFFCBD5E1),
                                width: 2,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: isHighRiskDetected ? const Color(0xFFDC2626) : const Color(0xFFCBD5E1),
                                width: 1.8,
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
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      side: const BorderSide(color: Color(0xFFDC2626), width: 2),
                                    ),
                                    title: const Row(
                                      children: [
                                        Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 28),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Not a Medicine',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0F172A),
                                              fontSize: 18,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    content: Text(
                                      validation.errorMessage ??
                                          '"$name" is not recognized as a medicine or pharmaceutical product. MedRemind is exclusively for medications, inhalers, patches, injections, and medical drops.\n\nPlease enter a recognized medication name.',
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF334155),
                                        height: 1.4,
                                      ),
                                    ),
                                    actions: [
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF0F172A),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        onPressed: () => Navigator.of(alertCtx).pop(),
                                        child: const Text('OK, EDIT NAME', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                );
                                return; // Stop here! Do NOT add non-medicine to the list!
                              }

                              final safetyInfo = emergencySafetyInfoController.text.trim();

                              final newMed = Medication(
                                id: 'med_${DateTime.now().millisecondsSinceEpoch}',
                                name: name,
                                dosage: dosageController.text.trim().isEmpty ? '1 Tablet' : dosageController.text.trim(),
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
                              backgroundColor: const Color(0xFF0F172A),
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
  Future<void> _syncOfflineChanges() async {
    for (final med in _medications) {
      if (!med.isSynced) {
        await _dbHelper.markAsSynced(med.id);
      }
    }

    await _loadMedications();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF15803D),
        content: Text(
          '✔ All records are up to date and backed up!',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalCount == 0 ? 0.0 : _takenCount / _totalCount;
    final filtered = _filteredMedications;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Figure-Ground: Calm light gray canvas behind pure white cards
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 3,
        toolbarHeight: 62,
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
          // Adherence History Log button
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (ctx) => const AdherenceHistoryModal(),
              );
            },
            icon: const Icon(Icons.history_rounded, color: Colors.white),
            tooltip: 'Adherence History',
          ),
          // App Settings (Font Size, Dark/Light Mode)
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => const SettingsModal(),
              );
            },
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            tooltip: 'Settings (Theme & Font Size)',
          ),
          // 1-Tap Discreet/Silent Mode Switcher (Meeting / Exam mode)
          IconButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final newMode = _notificationMode == 'sound' ? 'vibrate_only' : 'sound';
              await _dbHelper.setNotificationMode(newMode);
              if (!mounted) return;
              setState(() {
                _notificationMode = newMode;
              });
              messenger.hideCurrentSnackBar();
              messenger.showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: newMode == 'vibrate_only' ? const Color(0xFF0F172A) : const Color(0xFF15803D),
                  duration: const Duration(seconds: 3),
                  content: Text(
                    newMode == 'vibrate_only'
                        ? '📳 Discreet Mode Active: Silent with repeating vibration (Exam/Meeting).'
                        : '🔊 Normal Sound Mode Active: Audio chime + vibration enabled.',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              );
            },
            icon: Icon(
              _notificationMode == 'vibrate_only' ? Icons.vibration_rounded : Icons.volume_up_rounded,
              color: _notificationMode == 'vibrate_only' ? Colors.amberAccent : Colors.white,
            ),
            tooltip: _notificationMode == 'vibrate_only'
                ? 'Mode: Discreet (Silent & Vibrate) • Tap to switch'
                : 'Mode: Sound & Vibrate • Tap to switch',
          ),
          IconButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await NotificationService.instance.showTestNotification();
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text(_notificationMode == 'vibrate_only'
                      ? '📳 Test alert sent (Silent & Vibration pattern)!'
                      : '🔔 Test alert sent (Sound & Vibration)!'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.notifications_active_outlined, color: Colors.white),
            tooltip: 'Trigger Test Alert',
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: InkWell(
              onTap: _unsyncedCount > 0 ? _syncOfflineChanges : null,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _unsyncedCount > 0
                      ? const Color(0xFFD97706)
                      : const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _unsyncedCount > 0 ? Icons.sync : Icons.cloud_done,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _unsyncedCount > 0 ? 'Sync ($_unsyncedCount)' : 'Synced',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMedicationDialog,
        backgroundColor: const Color(0xFF0F172A),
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
                              const Text(
                                'No Medications in this View',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap "+ ADD MEDICATION" below to add a reminder to your device.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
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
                          (context, index) {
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
                                  await _dbHelper.deleteMedication(med.id);
                                  await _loadMedications();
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
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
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
              Text(
                '$_takenCount of $_totalCount Taken',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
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
        bg = const Color(0xFF0F172A);
        border = Colors.black;
        text = Colors.white;
      }
    } else {
      bg = Colors.white;
      border = isWarningChip ? const Color(0xFFF87171) : const Color(0xFFCBD5E1);
      text = isWarningChip ? const Color(0xFFB91C1C) : const Color(0xFF334155);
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
