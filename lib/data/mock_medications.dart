import '../models/medication.dart';

/// Comprehensive mock data to populate the daily checklist in MedRemind.
/// Contains both standard maintenance medications and high-risk medications
/// (such as Painkillers and Cetirizine) to demonstrate safety warnings.
final List<Medication> mockMedications = [
  Medication(
    id: 'med_001',
    name: 'Lisinopril 10mg',
    dosage: '1 Tablet daily',
    scheduledTime: '08:00 AM',
    category: 'Morning',
    instructions: 'Take with a glass of water. Helps manage blood pressure.',
    isTaken: true,
    updatedAt: DateTime.now().subtract(const Duration(hours: 4)).millisecondsSinceEpoch,
    isSynced: true,
  ),
  Medication(
    id: 'med_002',
    name: 'Metformin 500mg',
    dosage: '1 Tablet twice daily',
    scheduledTime: '08:30 AM',
    category: 'Morning',
    instructions: 'Take immediately after breakfast to avoid stomach upset.',
    isTaken: true,
    updatedAt: DateTime.now().subtract(const Duration(hours: 3)).millisecondsSinceEpoch,
    isSynced: true,
  ),
  Medication(
    id: 'med_003',
    name: 'Painkillers (Acetaminophen / Codeine)',
    dosage: '1 Capsule every 8 hours as needed',
    scheduledTime: '12:00 PM',
    category: 'Afternoon',
    instructions: 'Take only when severe pain occurs. Do NOT exceed prescribed quantity.',
    isTaken: false,
    updatedAt: DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
    isSynced: false, // Unsynced local mutation demonstration
  ),
  Medication(
    id: 'med_004',
    name: 'Cetirizine 10mg',
    dosage: '1 Tablet once daily',
    scheduledTime: '02:00 PM',
    category: 'Afternoon',
    instructions: 'Take for seasonal allergic rhinitis. May cause slight drowsiness.',
    isTaken: false,
    updatedAt: DateTime.now().subtract(const Duration(minutes: 45)).millisecondsSinceEpoch,
    isSynced: true,
  ),
  Medication(
    id: 'med_005',
    name: 'Atorvastatin 20mg',
    dosage: '1 Tablet at bedtime',
    scheduledTime: '08:00 PM',
    category: 'Evening',
    instructions: 'Take with or without food for cholesterol control.',
    isTaken: false,
    updatedAt: DateTime.now().subtract(const Duration(minutes: 20)).millisecondsSinceEpoch,
    isSynced: false,
  ),
  Medication(
    id: 'med_006',
    name: 'Vitamin D3 2000 IU',
    dosage: '1 Softgel daily',
    scheduledTime: '09:00 PM',
    category: 'Evening',
    instructions: 'Take with an evening meal containing healthy fats.',
    isTaken: false,
    updatedAt: DateTime.now().subtract(const Duration(minutes: 10)).millisecondsSinceEpoch,
    isSynced: true,
  ),
];

