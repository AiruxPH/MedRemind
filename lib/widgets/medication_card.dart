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
        : (isTaken ? const Color(0xFF16A34A) : Colors.black); // Green when taken, Black default

    return Card(
      // 1. LAW OF COMMON REGION: Elevated drop shadow, thick border, distinct bounding surface
      elevation: 5.0,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      color: Colors.white, // Figure: Pure White Surface
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: borderColor,
          width: isHighRisk ? 3.5 : 2.8, // Thick, unambiguous bounding border
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // PROMINENT RED OVERDOSE WARNING (For High-Risk Medications like Painkillers / Cetirizine)
          if (isHighRisk) _buildProminentRedOverdoseBanner(context),

          // 2. LAW OF PROXIMITY & COMMON REGION: Generous padding enclosing grouped elements
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // LEFT SIDE (PROXIMITY): Tightly grouped pill icon, time badge, medication name & dosage
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sub-group: Pill icon + Time badge + Sync indicator
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isHighRisk ? const Color(0xFFFEE2E2) : const Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isHighRisk ? const Color(0xFFDC2626) : Colors.black,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.medication_rounded,
                              size: 22,
                              color: isHighRisk ? const Color(0xFFDC2626) : Colors.black,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // High-contrast Scheduled Time Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black,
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
                                const SizedBox(width: 5),
                                Text(
                                  medication.scheduledTime,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildSyncStatusBadge(),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // 3. FIGURE-GROUND: Pure Black Text for maximum contrast and legibility
                      Text(
                        medication.name,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.black, // Pure Black Figure
                          decoration: isTaken ? TextDecoration.lineThrough : null,
                          decorationThickness: 2.5,
                          decorationColor: const Color(0xFF16A34A),
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Dosage Information tightly coupled to the name
                      Row(
                        children: [
                          const Icon(
                            Icons.medication_liquid_rounded,
                            size: 18,
                            color: Color(0xFF0284C7),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              medication.dosage,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.black, // Pure Black
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Instructions (if present)
                      if (medication.instructions.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          medication.instructions,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 14),

                // RIGHT SIDE (PROXIMITY): Massive, easy-to-tap 'Mark Taken' button directly adjacent
                _buildMassiveMarkTakenButton(context, isTaken),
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
      height: 98, // Massive touch target for seniors with tremors or visual impairments
      child: ElevatedButton(
        onPressed: onToggleTaken,
        style: ElevatedButton.styleFrom(
          backgroundColor: isTaken ? const Color(0xFF15803D) : Colors.black,
          foregroundColor: Colors.white,
          elevation: 4,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isTaken ? const Color(0xFF166534) : Colors.black,
              width: 2.5,
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isTaken ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 28,
              color: isTaken ? Colors.white : const Color(0xFF38BDF8),
            ),
            const SizedBox(height: 4),
            Text(
              isTaken ? 'MEDICATION TAKEN' : 'MARK AS TAKEN',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
                height: 1.15,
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
