import 'package:flutter/material.dart';
import '../models/medication.dart';

/// Senior-Friendly Medication Card built strictly on Gestalt Design Principles:
/// 
/// 1. LAW OF COMMON REGION: Every medication item is enclosed in its own distinct [Card]
///    widget with elevated drop shadows, a 3px thick border, and generous internal padding.
/// 
/// 2. LAW OF PROXIMITY: Pill icon, scheduled time, medication name, and dosage are
///    tightly grouped together on the left side of the card, directly adjacent to a massive,
///    high-contrast 'Mark Taken' button on the right.
/// 
/// 3. FIGURE-GROUND CONTRAST: Pure black text (#000000) on a pure white Card (#FFFFFF),
///    elevated over a light gray canvas background (#F1F5F9) for zero cognitive friction.
class MedicationCard extends StatelessWidget {
  final Medication medication;
  final VoidCallback onToggleTaken;
  final VoidCallback? onSnooze;
  final VoidCallback? onSkip;
  final VoidCallback? onTapDetails;

  const MedicationCard({
    super.key,
    required this.medication,
    required this.onToggleTaken,
    this.onSnooze,
    this.onSkip,
    this.onTapDetails,
  });

  @override
  Widget build(BuildContext context) {
    final hasEmergencyWarning = medication.isHighRisk ||
        (medication.emergencySafetyInfo != null &&
            medication.emergencySafetyInfo!.trim().isNotEmpty);
    final isHighRisk = hasEmergencyWarning;
    final isTaken = medication.isTaken;

    // Responsive border color: Alert Crimson Red for emergency safety warnings
    final Color borderColor = hasEmergencyWarning
        ? const Color(0xFFDC2626) // Alert Crimson Red
        : (isTaken ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1)); // Green when taken, clean Slate-300 default

    return Card(
      elevation: isTaken ? 1.0 : 3.0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      color: Colors.white,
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
          // PROMINENT RED OVERDOSE / EMERGENCY SAFETY WARNING BANNER
          if (hasEmergencyWarning) _buildProminentRedOverdoseBanner(context),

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
                        isTaken ? Icons.check_circle_rounded : Icons.medication_rounded,
                        size: 20,
                        color: isHighRisk
                            ? const Color(0xFFDC2626)
                            : (isTaken ? const Color(0xFF16A34A) : const Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Medication Name (Responsive font sizing, preventing awkward line wrapping)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medication.name,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                              decoration: isTaken ? TextDecoration.lineThrough : null,
                              decorationThickness: 2.2,
                              decorationColor: const Color(0xFF16A34A),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            medication.dosage,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Primary Direct Check Action Button (Compact and clean)
                    _buildPrimaryCheckButton(context, isTaken),
                  ],
                ),

                const SizedBox(height: 10),

                // Subtle Divider separating Primary Action from Schedule Information
                const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

                const SizedBox(height: 8),

                // Bottom Row: Scheduled Time Window + Sync Status + Snooze & Skip Actions
                Row(
                  children: [
                    // High-contrast Scheduled Time Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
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
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    _buildSyncStatusBadge(),
                    if (isTaken) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: const Color(0xFF16A34A), width: 1),
                        ),
                        child: const Text(
                          'COMPLETED',
                          style: TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    // Quick Action Buttons: Snooze & Skip
                    if (!isTaken) ...[
                      InkWell(
                        onTap: onSnooze,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFD97706), width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.snooze_rounded, size: 14, color: Color(0xFFB45309)),
                              SizedBox(width: 3),
                              Text(
                                'Snooze',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: onSkip,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF94A3B8), width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.skip_next_rounded, size: 14, color: Color(0xFF64748B)),
                              SizedBox(width: 3),
                              Text(
                                'Skip',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                if (medication.instructions.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    medication.instructions,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Compact, senior-friendly 'Mark Taken' button placed directly on the right side of the card
  Widget _buildPrimaryCheckButton(BuildContext context, bool isTaken) {
    return SizedBox(
      height: 44,
      child: ElevatedButton(
        onPressed: onToggleTaken,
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
    );
  }

  /// Prominent, high-contrast Red Overdose Alert Banner (Clean and compact)
  Widget _buildProminentRedOverdoseBanner(BuildContext context) {
    final warningText = (medication.emergencySafetyInfo != null &&
            medication.emergencySafetyInfo!.trim().isNotEmpty)
        ? medication.emergencySafetyInfo!
        : medication.overdoseWarning;

    return Container(
      width: double.infinity,
      color: const Color(0xFFDC2626), // Vivid Crimson Red
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
                size: 20,
              ),
              SizedBox(width: 6),
              Expanded(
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
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              warningText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Offline Sync status indicator (Local storage readiness)
  Widget _buildSyncStatusBadge() {
    if (medication.isSynced) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF16A34A), width: 1),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_done, size: 12, color: Color(0xFF16A34A)),
            SizedBox(width: 4),
            Text(
              'Synced',
              style: TextStyle(
                color: Color(0xFF15803D),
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
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFD97706), width: 1),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 12, color: Color(0xFFD97706)),
            SizedBox(width: 4),
            Text(
              'Offline',
              style: TextStyle(
                color: Color(0xFFB45309),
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
