import 'package:flutter/material.dart';
import '../models/medication.dart';

/// Senior-Friendly, High-Contrast Medication Card.
/// Incorporates large typography, prominent interactive touch targets (56+ dp),
/// strong visual borders, clear status badges, and a prominent red overdose warning
/// banner whenever the medication matches high-risk criteria (e.g. Painkillers, Cetirizine).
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

    // High contrast border styling for senior visibility
    final borderColor = isHighRisk
        ? const Color(0xFFDC2626) // Vivid Alert Red
        : (isTaken ? const Color(0xFF16A34A) : const Color(0xFF1E293B)); // Forest Green or Deep Slate

    final cardBackgroundColor = isHighRisk
        ? const Color(0xFFFFF5F5) // Subtle tinted alert background
        : (isTaken ? const Color(0xFFF0FDF4) : Colors.white);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: isHighRisk ? 3.0 : 2.5, // Thicker border for high contrast and alerts
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ==========================================
            // PROMINENT RED OVERDOSE SAFETY WARNING
            // ==========================================
            if (isHighRisk) _buildProminentRedOverdoseBanner(context),

            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timing & Category Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Time badge with large text & high contrast
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A), // Dark slate
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time_filled,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              medication.scheduledTime,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Offline Sync Status indicator
                      _buildSyncStatusBadge(),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Medication Name (Extra Large Senior Font)
                  Text(
                    medication.name,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0F172A),
                      decoration: isTaken ? TextDecoration.lineThrough : null,
                      decorationThickness: 2.5,
                      decorationColor: const Color(0xFF16A34A),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Dosage badge / text
                  Row(
                    children: [
                      const Icon(
                        Icons.medication_liquid_rounded,
                        color: Color(0xFF0284C7),
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          medication.dosage,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Instructions box with clear contrast
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: Color(0xFF475569),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            medication.instructions,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Large Senior-Friendly Action Button / Checklist Toggle
                  _buildLargeActionChecklistButton(context, isTaken),
                ],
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
                size: 28,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'HIGH-RISK MEDICATION • OVERDOSE WARNING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              medication.overdoseWarning,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.3,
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF16A34A), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.cloud_done, size: 16, color: Color(0xFF16A34A)),
            SizedBox(width: 4),
            Text(
              'Synced',
              style: TextStyle(
                color: Color(0xFF15803D),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFD97706), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.cloud_off, size: 16, color: Color(0xFFD97706)),
            SizedBox(width: 4),
            Text(
              'Offline (Pending)',
              style: TextStyle(
                color: Color(0xFFB45309),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
  }

  /// Large, accessible button designed for older adults
  Widget _buildLargeActionChecklistButton(BuildContext context, bool isTaken) {
    return SizedBox(
      width: double.infinity,
      height: 58, // Generous touch target for senior usability
      child: ElevatedButton(
        onPressed: onToggleTaken,
        style: ElevatedButton.styleFrom(
          backgroundColor: isTaken ? const Color(0xFF15803D) : const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isTaken ? const Color(0xFF166534) : Colors.black,
              width: 2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isTaken ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 28,
              color: isTaken ? Colors.white : const Color(0xFF38BDF8),
            ),
            const SizedBox(width: 12),
            Text(
              isTaken ? 'MEDICATION TAKEN' : 'MARK AS TAKEN',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
