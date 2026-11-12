import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/emergency_profile.dart';

/// Simple, high-contrast input form screen to enter or update the user's
/// single EmergencyProfile in local SQLite storage.
class EditEmergencyProfileScreen extends StatefulWidget {
  final EmergencyProfile? existingProfile;

  const EditEmergencyProfileScreen({
    super.key,
    this.existingProfile,
  });

  @override
  State<EditEmergencyProfileScreen> createState() =>
      _EditEmergencyProfileScreenState();
}

class _EditEmergencyProfileScreenState
    extends State<EditEmergencyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  late final TextEditingController _nameController;
  late final TextEditingController _bloodTypeController;
  late final TextEditingController _allergiesController;
  late final TextEditingController _emergencyContactController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.existingProfile;
    _nameController = TextEditingController(text: profile?.name ?? '');
    _bloodTypeController = TextEditingController(text: profile?.bloodType ?? '');
    _allergiesController = TextEditingController(text: profile?.allergies ?? '');
    _emergencyContactController =
        TextEditingController(text: profile?.emergencyContactName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bloodTypeController.dispose();
    _allergiesController.dispose();
    _emergencyContactController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final profileToSave = EmergencyProfile(
        id: EmergencyProfile.singletonId,
        name: _nameController.text.trim(),
        bloodType: _bloodTypeController.text.trim(),
        allergies: _allergiesController.text.trim().isEmpty
            ? 'No known allergies'
            : _allergiesController.text.trim(),
        emergencyContactName: _emergencyContactController.text.trim(),
        updatedAt: now,
      );

      // Saves to SQLite using an UPDATE if profile exists or INSERT if new
      if (widget.existingProfile != null) {
        await _dbHelper.updateEmergencyProfile(profileToSave);
      } else {
        await _dbHelper.saveEmergencyProfile(profileToSave);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text(
              'Failed to save profile: $e',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingProfile != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 4,
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? 'Edit Medical ID' : 'Create Medical ID',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            const Text(
              'Offline Emergency Profile',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Informational banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF93C5FD), width: 1.5),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline_rounded, color: Color(0xFF1D4ED8), size: 26),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This medical ID is stored strictly offline on this device for first responders.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E40AF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Field 1: Name
                _buildFormField(
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'e.g. Eleanor M. Vance',
                  icon: Icons.person_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the patient’s full name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Field 2: Blood Type
                _buildFormField(
                  controller: _bloodTypeController,
                  label: 'Blood Type',
                  hint: 'e.g. O+, A+, B-, AB+',
                  icon: Icons.bloodtype_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a blood type (e.g. O+, A+, Unknown)';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Field 3: Allergies
                _buildFormField(
                  controller: _allergiesController,
                  label: 'Allergies',
                  hint: 'e.g. Penicillin, Sulfa, Aspirin (or None)',
                  icon: Icons.warning_amber_rounded,
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please state any allergies or enter "None"';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Field 4: Emergency Contact Name
                _buildFormField(
                  controller: _emergencyContactController,
                  label: 'Emergency Contact Name',
                  hint: 'e.g. Sarah Vance-Miller (Daughter)',
                  icon: Icons.contact_emergency_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an emergency contact name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                // Save Action Button
                SizedBox(
                  height: 62,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveProfile,
                    icon: const Icon(Icons.save_rounded, size: 28),
                    label: Text(
                      _isSaving ? 'SAVING...' : 'SAVE MEDICAL ID',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFF0284C7), width: 2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: Color(0xFF475569),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 16,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.normal,
            ),
            prefixIcon: Icon(icon, color: const Color(0xFF0F172A), size: 26),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF0F172A), width: 2.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDC2626), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          validator: validator,
        ),
      ],
    );
  }
}
