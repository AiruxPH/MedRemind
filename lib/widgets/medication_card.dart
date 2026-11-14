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
  final VoidCallback? onTapDetails;

  const MedicationCard({
    super.key,
    required this.medication,
    required this.onToggleTaken,
    this.onTapDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isHighRisk = medication.isHighRisk;
    final isTaken = medication.isTaken;

    // Thick border color enforcing high visual contrast and safety status
    final Color borderColor = isHighRisk
        ? const Color(0xFFDC2626) // Alert Crimson Red
        : (isTaken ? const Color(0xFF16A34A) : const Color(0xFF0F172A)); // Green when taken, Slate default

    return Card(
      elevation: isTaken ? 2.0 : 6.0,
      shadowColor: Colors.black.withValues(alpha: 0.16),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: borderColor,
          width: isHighRisk ? 3.5 : 2.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // PROMINENT RED OVERDOSE WARNING (For High-Risk Medications like Painkillers / Cetirizine)
          if (isHighRisk) _buildProminentRedOverdoseBanner(context),

          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Primary visual focus — Medication Name on Left, Large Check Button on Right
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Pill Icon Indicator
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isHighRisk
                            ? const Color(0xFFFEE2E2)
                            : (isTaken ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9)),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isHighRisk
                              ? const Color(0xFFDC2626)
                              : (isTaken ? const Color(0xFF16A34A) : const Color(0xFF0F172A)),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        isTaken ? Icons.check_circle_rounded : Icons.medication_rounded,
                        size: 26,
                        color: isHighRisk
                            ? const Color(0xFFDC2626)
                            : (isTaken ? const Color(0xFF16A34A) : const Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Medication Name (Pure Black, bold and large)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medication.name,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                              decoration: isTaken ? TextDecoration.lineThrough : null,
                              decorationThickness: 2.5,
                              decorationColor: const Color(0xFF16A34A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            medication.dosage,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Primary Direct Check Action Button
                    _buildMassiveMarkTakenButton(context, isTaken),
                  ],
                ),

                const SizedBox(height: 14),

                // Divider separating Primary Focus from Secondary Schedule/Status Details
                const Divider(height: 1, thickness: 1.5, color: Color(0xFFE2E8F0)),

                const SizedBox(height: 12),

                // Bottom Row: Scheduled Time Window + Sync Status + Instructions
                Row(
                  children: [
                    // High-contrast Scheduled Time Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time_filled,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            medication.scheduledTime,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildSyncStatusBadge(),
                    if (isTaken) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF16A34A), width: 1.2),
                        ),
                        child: const Text(
                          'COMPLETED',
                          style: TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                if (medication.instructions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    medication.instructions,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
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

  /// Massive, senior-friendly 'Mark Taken' button placed directly on the right side of the card
  Widget _buildMassiveMarkTakenButton(BuildContext context, bool isTaken) {
    return SizedBox(
      width: 124,
      height: 64,
      child: ElevatedButton(
        onPressed: onToggleTaken,
        style: ElevatedButton.styleFrom(
          backgroundColor: isTaken ? const Color(0xFF15803D) : const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          elevation: isTaken ? 1 : 4,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isTaken ? const Color(0xFF166534) : const Color(0xFF0F172A),
              width: 2.2,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isTaken ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 24,
              color: isTaken ? Colors.white : const Color(0xFF38BDF8),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                isTaken ? 'MEDICATION TAKEN' : 'MARK AS TAKEN',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Prominent, high-contrast Red Overdose Alert Banner
  Widget _buildProminentRedOverdoseBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFDC2626), // Vivid Crimson Red
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
                size: 26,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'HIGH-RISK MEDICATION • OVERDOSE WARNING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              medication.overdoseWarning,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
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
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF16A34A), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.cloud_done, size: 14, color: Color(0xFF16A34A)),
            SizedBox(width: 4),
            Text(
              'Synced',
              style: TextStyle(
                color: Color(0xFF15803D),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFD97706), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.cloud_off, size: 14, color: Color(0xFFD97706)),
            SizedBox(width: 4),
            Text(
              'Offline',
              style: TextStyle(
                color: Color(0xFFB45309),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
  }
}
