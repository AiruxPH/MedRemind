import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/emergency_profile.dart';
import 'edit_emergency_profile_screen.dart';

/// Clean, high-contrast, static 'Medical ID Card' screen.
/// Fetches the user's single EmergencyProfile from local SQLite storage.
/// Strictly offline-accessible with no active telephony or 'Call 911' buttons.
/// Provides an 'Edit' icon in the top corner to update profile details.
class EmergencyInfoScreen extends StatefulWidget {
  const EmergencyInfoScreen({super.key});

  @override
  State<EmergencyInfoScreen> createState() => _EmergencyInfoScreenState();
}

class _EmergencyInfoScreenState extends State<EmergencyInfoScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  EmergencyProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  /// Loads the single EmergencyProfile record directly from local SQLite.
  Future<void> _loadProfile({bool showLoading = true}) async {
    if (showLoading && _profile == null) {
      setState(() => _isLoading = true);
    }
    try {
      final profile = await _dbHelper.getEmergencyProfile();
      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Navigates to the input form screen to either create a new profile
  /// or edit existing details (pre-filling inputs).
  Future<void> _openEditForm([EmergencyProfile? existing]) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditEmergencyProfileScreen(existingProfile: existing),
      ),
    );

    if (updated == true) {
      await _loadProfile(showLoading: false);
    }
  }

  String _formatUpdatedAt(int timestamp) {
    if (timestamp <= 0) return 'Just now';
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final year = dt.year;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$month/$day/$year at $hour:$minute $amPm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 4,
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Medical ID Card',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              'Offline First-Responder Profile',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          // Top corner Edit icon button
          if (_profile != null)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                icon: const Icon(Icons.edit_rounded, size: 28),
                tooltip: 'Edit Medical ID',
                onPressed: () => _openEditForm(_profile),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF0F172A),
              ),
            )
          : SafeArea(
              child: _profile == null ? _buildEmptyState() : _buildMedicalIdCard(),
            ),
    );
  }

  /// Empty state displayed when no emergency profile has been saved yet in SQLite.
  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF94A3B8), width: 2),
                    ),
                    child: const Icon(
                      Icons.badge_rounded,
                      size: 44,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'No Emergency Profile Found',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Set up your offline Medical ID so paramedics, caregivers, and first responders can immediately check your blood type, allergies, and emergency contact.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: () => _openEditForm(),
                      icon: const Icon(Icons.add_rounded, size: 28),
                      label: const Text(
                        'CREATE MEDICAL ID',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Clean, high-contrast, static Medical ID card.
  /// Strictly offline-accessible with no active telephony or 'Call 911' buttons.
  Widget _buildMedicalIdCard() {
    final profile = _profile!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Offline Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.offline_pin_rounded, color: Color(0xFF16A34A), size: 20),
                SizedBox(width: 8),
                Text(
                  '100% Offline • Stored Safely On This Device',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF334155),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // High-Contrast Medical Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF0F172A), width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon and edit shortcut
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.medical_services_rounded, color: Color(0xFFDC2626), size: 28),
                        SizedBox(width: 10),
                        Text(
                          'MEDICAL ID CARD',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => _openEditForm(_profile),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF0F172A), width: 1.5),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.edit, size: 16, color: Color(0xFF0F172A)),
                            SizedBox(width: 4),
                            Text(
                              'EDIT',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const Divider(height: 28, thickness: 2, color: Color(0xFF0F172A)),

                // 1. Patient Name
                _buildCardSection(
                  label: 'PATIENT NAME',
                  value: profile.name,
                  icon: Icons.person_rounded,
                  iconColor: const Color(0xFF0284C7),
                  isPrimary: true,
                ),

                const SizedBox(height: 20),

                // 2. Blood Type (High-contrast red badge)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFCA5A5), width: 1.5),
                      ),
                      child: const Icon(
                        Icons.bloodtype_rounded,
                        color: Color(0xFFDC2626),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'BLOOD TYPE',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF64748B),
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC2626),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              profile.bloodType.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 3. Allergies (Alert styling)
                _buildCardSection(
                  label: 'KNOWN ALLERGIES',
                  value: profile.allergies,
                  icon: Icons.warning_amber_rounded,
                  iconColor: const Color(0xFFD97706),
                  isAlert: true,
                ),

                const SizedBox(height: 20),

                // 4. Emergency Contact Name
                _buildCardSection(
                  label: 'EMERGENCY CONTACT',
                  value: profile.emergencyContactName,
                  icon: Icons.contact_emergency_rounded,
                  iconColor: const Color(0xFF059669),
                ),

                const SizedBox(height: 24),
                const Divider(height: 2, thickness: 1.5, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 12),

                // Last Updated Timestamp
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Last saved on device:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    Text(
                      _formatUpdatedAt(profile.updatedAt),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardSection({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    bool isPrimary = false,
    bool isAlert = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isAlert
                ? const Color(0xFFFEF3C7)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isAlert
                  ? const Color(0xFFFCD34D)
                  : const Color(0xFFCBD5E1),
              width: 1.5,
            ),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF64748B),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: isPrimary ? 24 : 18,
                  fontWeight: FontWeight.w900,
                  color: isAlert ? const Color(0xFFB45309) : const Color(0xFF0F172A),
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
