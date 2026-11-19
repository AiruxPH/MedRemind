import 'package:flutter/material.dart';
import '../models/medication.dart';

/// Senior-Friendly Medication Card built strictly on Gestalt Design Principles:
/// 
/// 1. LAW OF COMMON REGION: Every medication item is enclosed in its own distinct [Card]
///    widget with elevated drop shadows, a thick border, and generous internal padding.
/// 
/// 2. LAW OF PROXIMITY: Pill icon, scheduled time, medication name, and dosage are
///    tightly grouped together on the left side of the card, directly adjacent to a massive,
///    high-contrast 'Mark Taken' button on the right.
/// 
/// 3. FIGURE-GROUND CONTRAST: Pure black text (#000000) on a pure white Card (#FFFFFF),
///    elevated over a light gray canvas background (#F1F5F9) for zero cognitive friction.
/// 
/// 4. COLLAPSIBLE CONTENTS: Prominent high-risk overdose warnings and extended instructions
///    are collapsable to keep the schedule compact while allowing instant inspection.
class MedicationCard extends StatefulWidget {
  final Medication medication;
  final VoidCallback onToggleTaken;
  final VoidCallback? onTookNextDay;
  final VoidCallback? onSnooze;
  final VoidCallback? onSkip;
  final VoidCallback? onTapDetails;

  const MedicationCard({
    super.key,
    required this.medication,
    required this.onToggleTaken,
    this.onTookNextDay,
    this.onSnooze,
    this.onSkip,
    this.onTapDetails,
  });

  @override
  State<MedicationCard> createState() => _MedicationCardState();
}

class _MedicationCardState extends State<MedicationCard> {
  bool _isWarningExpanded = false;
  bool _isInstructionsExpanded = false;

  (IconData, String) _getMedicineTypeInfo(Medication med) {
    final cat = med.category.toLowerCase();
    final combined = '${med.name} ${med.dosage} ${med.instructions} $cat'.toLowerCase();
    if (cat.contains('injection') || combined.contains('injection') || combined.contains('insulin') || combined.contains('unit')) {
      return (Icons.vaccines_rounded, 'Injection');
    }
    if (cat.contains('inhaler') || combined.contains('inhaler') || combined.contains('puff')) {
      return (Icons.air_rounded, 'Inhaler');
    }
    if (cat.contains('patch') || combined.contains('patch')) {
      return (Icons.healing_rounded, 'Skin Patch');
    }
    if (cat.contains('drop') || combined.contains('drop') || combined.contains('drops')) {
      return (Icons.water_drop_rounded, 'Liquid Drops');
    }
    return (Icons.medication_rounded, 'Tablet');
  }

  @override
  Widget build(BuildContext context) {
    final medication = widget.medication;
    final hasEmergencyWarning = medication.isHighRisk ||
        (medication.emergencySafetyInfo != null &&
            medication.emergencySafetyInfo!.trim().isNotEmpty);
    final isHighRisk = hasEmergencyWarning;
    final isTaken = medication.isTaken;
    final (medicineIcon, medicineTypeName) = _getMedicineTypeInfo(medication);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Responsive border color: Alert Crimson Red for emergency safety warnings
    final Color borderColor = hasEmergencyWarning
        ? const Color(0xFFDC2626) // Alert Crimson Red
        : (isTaken ? const Color(0xFF16A34A) : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)));

    return Card(
      elevation: isTaken ? 1.0 : 3.0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: borderColor,
          width: hasEmergencyWarning ? 2.5 : 1.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // COLLAPSIBLE RED OVERDOSE / EMERGENCY SAFETY WARNING BANNER
          if (hasEmergencyWarning) _buildCollapsibleRedOverdoseBanner(context),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Primary visual focus — Icon + Medication Name & Dosage + Check Action Button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Pill Icon Indicator (Responsive sizing)
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: isHighRisk
                            ? const Color(0xFFFEE2E2)
                            : (isTaken ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9)),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isHighRisk
                              ? const Color(0xFFDC2626)
                              : (isTaken ? const Color(0xFF16A34A) : const Color(0xFF0F172A)),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        isTaken ? Icons.check_circle_rounded : medicineIcon,
                        size: 20,
                        color: isHighRisk
                            ? const Color(0xFFDC2626)
                            : (isTaken ? const Color(0xFF16A34A) : const Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Medication Name & Delivery Type Badge (Responsive font sizing)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medication.name,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Colors.black,
                              decoration: isTaken ? TextDecoration.lineThrough : null,
                              decorationThickness: 2.2,
                              decorationColor: const Color(0xFF16A34A),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(medicineIcon, size: 11, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
                                    const SizedBox(width: 3),
                                    Text(
                                      medicineTypeName.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                medication.dosage,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Primary Direct Check Action Button + Next Day Option
                    _buildPrimaryCheckButton(context, isTaken),
                  ],
                ),

                const SizedBox(height: 10),

                // Subtle Divider separating Primary Action from Schedule Information
                Divider(height: 1, thickness: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),

                const SizedBox(height: 8),

                // Bottom Section: Scheduled Time Window + Sync Status + Snooze & Skip Actions
                // Built adaptively with LayoutBuilder to prevent overflow on small phone screens (e.g. 320-360dp)
                // or when scheduled time has long text such as 'Every 1 Day (8:00 AM)'
                LayoutBuilder(
                  builder: (context, constraints) {
                    final timeBadge = Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time_filled,
                            color: Colors.white,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            medication.scheduledTime,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    );

                    final completedBadge = Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: isDark ? const Color(0xFF059669) : const Color(0xFF16A34A),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'COMPLETED',
                        style: TextStyle(
                          color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    );

                    final snoozeButton = InkWell(
                      onTap: widget.onSnooze,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF78350F).withValues(alpha: 0.4) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFFD97706),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.snooze_rounded,
                              size: 14,
                              color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Snooze',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    final skipButton = InkWell(
                      onTap: widget.onSkip,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Skip (X)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    // When taken, wrap the badges to prevent overflow on small screens
                    if (isTaken) {
                      return Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          timeBadge,
                          _buildSyncStatusBadge(),
                          completedBadge,
                        ],
                      );
                    }

                    // For untaken medications: Check if screen width or schedule length causes a single row to overflow.
                    // If schedule string is long (e.g. 'Every 1 Day (8:00 AM)') or width is compact (< 360),
                    // format cleanly with schedule on row 1 and snooze/skip actions on row 2.
                    final isCompact = constraints.maxWidth < 360 || medication.scheduledTime.length > 10;

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              timeBadge,
                              _buildSyncStatusBadge(),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              snoozeButton,
                              const SizedBox(width: 6),
                              skipButton,
                            ],
                          ),
                        ],
                      );
                    }

                    // On wider screens with short schedules (e.g. '8:00 AM'), layout in a single line with Spacer
                    return Row(
                      children: [
                        timeBadge,
                        const SizedBox(width: 6),
                        _buildSyncStatusBadge(),
                        const Spacer(),
                        snoozeButton,
                        const SizedBox(width: 6),
                        skipButton,
                      ],
                    );
                  },
                ),

                // Collapsible instructions
                if (medication.instructions.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isInstructionsExpanded = !_isInstructionsExpanded;
                      });
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              medication.instructions,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                                height: 1.25,
                              ),
                              maxLines: _isInstructionsExpanded ? null : 2,
                              overflow: _isInstructionsExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                            ),
                          ),
                          if (medication.instructions.length > 50) ...[
                            const SizedBox(width: 4),
                            Icon(
                              _isInstructionsExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                              size: 16,
                              color: const Color(0xFF64748B),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Compact, senior-friendly 'Mark Taken' button + 'Took Next Day' button placed on right side of card
  Widget _buildPrimaryCheckButton(BuildContext context, bool isTaken) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          height: 38,
          child: ElevatedButton(
            onPressed: widget.onToggleTaken,
            style: ElevatedButton.styleFrom(
              backgroundColor: isTaken ? const Color(0xFF15803D) : const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              elevation: isTaken ? 0 : 2,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: isTaken ? const Color(0xFF166534) : const Color(0xFF0F172A),
                  width: 1.8,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isTaken ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: isTaken ? Colors.white : const Color(0xFF38BDF8),
                ),
                const SizedBox(width: 6),
                Text(
                  isTaken ? 'TAKEN' : 'MARK TAKEN',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isTaken && widget.onTookNextDay != null) ...[
          const SizedBox(height: 6),
          InkWell(
            onTap: widget.onTookNextDay,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF0369A1), width: 1.2),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_available_rounded, size: 13, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'TOOK NEXT DAY (+1)',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Collapsible Prominent Red Overdose Alert Banner
  Widget _buildCollapsibleRedOverdoseBanner(BuildContext context) {
    final medication = widget.medication;
    final warningText = (medication.emergencySafetyInfo != null &&
            medication.emergencySafetyInfo!.trim().isNotEmpty)
        ? medication.emergencySafetyInfo!
        : medication.overdoseWarning;

    return InkWell(
      onTap: () {
        setState(() {
          _isWarningExpanded = !_isWarningExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        color: const Color(0xFFDC2626), // Vivid Crimson Red
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'HIGH-RISK MEDICATION • OVERDOSE WARNING',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isWarningExpanded ? 'Collapse' : 'Details',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        _isWarningExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_isWarningExpanded) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  warningText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Offline Sync status indicator (Local storage readiness)
  Widget _buildSyncStatusBadge() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (widget.medication.isSynced) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF064E3B).withValues(alpha: 0.4) : const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: isDark ? const Color(0xFF059669) : const Color(0xFF16A34A), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_done, size: 12, color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF16A34A)),
            const SizedBox(width: 4),
            Text(
              'Synced',
              style: TextStyle(
                color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF78350F).withValues(alpha: 0.4) : const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFD97706), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 12, color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706)),
            const SizedBox(width: 4),
            Text(
              'Offline',
              style: TextStyle(
                color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
  }
}
