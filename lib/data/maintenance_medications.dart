/// Clinically validated common maintenance medications and high-risk safety definitions
/// derived from authoritative medical sources:
/// - World Health Organization (WHO) Model List of Essential Medicines
/// - American Heart Association (AHA) Guidelines
/// - American Diabetes Association (ADA) Standards of Care
/// - Institute for Safe Medication Practices (ISMP) List of High-Alert Medications
/// - US FDA Drug Safety Guidelines
library;

class MaintenanceMedicationPreset {
  final String name;
  final String defaultDosage;
  final String defaultInstructions;
  final String category;
  final String defaultSchedule;
  final bool isHighRisk;
  final String? emergencySafetyInfo;
  final String therapeuticClass;

  const MaintenanceMedicationPreset({
    required this.name,
    required this.defaultDosage,
    required this.defaultInstructions,
    this.category = 'Daily',
    this.defaultSchedule = '08:00 AM',
    this.isHighRisk = false,
    this.emergencySafetyInfo,
    required this.therapeuticClass,
  });
}

/// Verified list of common maintenance medications and narrow-therapeutic-index / high-risk drugs.
const List<MaintenanceMedicationPreset> commonMaintenanceMedications = [
  // -------------------------------------------------------------
  // 1. Cardiovascular & Blood Pressure (WHO / AHA Standards)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Amlodipine (Norvasc)',
    defaultDosage: '5 mg',
    defaultInstructions: 'Take once daily in the morning with water. Maintains healthy blood pressure.',
    therapeuticClass: 'Hypertension / Calcium Channel Blocker',
    defaultSchedule: '08:00 AM',
  ),
  MaintenanceMedicationPreset(
    name: 'Losartan (Cozaar)',
    defaultDosage: '50 mg',
    defaultInstructions: 'Take once daily with or without food. Protects kidneys and controls blood pressure.',
    therapeuticClass: 'Hypertension / ARB',
    defaultSchedule: '08:00 AM',
  ),
  MaintenanceMedicationPreset(
    name: 'Lisinopril (Zestril)',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take once daily in the morning. Report any persistent dry cough to doctor.',
    therapeuticClass: 'Hypertension / ACE Inhibitor',
    defaultSchedule: '08:00 AM',
  ),
  MaintenanceMedicationPreset(
    name: 'Metoprolol (Lopressor)',
    defaultDosage: '50 mg',
    defaultInstructions: 'Take with or immediately after a meal. Do not abruptly discontinue.',
    therapeuticClass: 'Cardiovascular / Beta-Blocker',
    defaultSchedule: '08:00 AM',
  ),
  MaintenanceMedicationPreset(
    name: 'Atorvastatin (Lipitor)',
    defaultDosage: '20 mg',
    defaultInstructions: 'Take once daily in the evening. Lowers LDL cholesterol and cardiovascular risk.',
    therapeuticClass: 'Cholesterol / Statin',
    defaultSchedule: '08:00 PM',
  ),
  MaintenanceMedicationPreset(
    name: 'Aspirin Low-Dose',
    defaultDosage: '81 mg',
    defaultInstructions: 'Take once daily with food. Secondary prevention against stroke and heart attacks.',
    therapeuticClass: 'Cardiovascular / Antiplatelet',
    defaultSchedule: '08:00 AM',
  ),

  // -------------------------------------------------------------
  // 2. Endocrine, Diabetes & Thyroid (ADA Standards)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Metformin (Glucophage)',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take with meals to prevent stomach upset. Primary type 2 diabetes maintenance.',
    therapeuticClass: 'Diabetes / Biguanide',
    defaultSchedule: '08:00 AM',
  ),
  MaintenanceMedicationPreset(
    name: 'Levothyroxine (Synthroid)',
    defaultDosage: '50 mcg',
    defaultInstructions: 'Take on an empty stomach with water, at least 30-60 minutes before breakfast.',
    therapeuticClass: 'Thyroid Hormone',
    defaultSchedule: '07:00 AM',
  ),
  MaintenanceMedicationPreset(
    name: 'Glipizide (Glucotrol)',
    defaultDosage: '5 mg',
    defaultInstructions: 'Take 30 minutes before first meal of the day. Monitor for hypoglycemia signs.',
    therapeuticClass: 'Diabetes / Sulfonylurea',
    defaultSchedule: '07:30 AM',
  ),

  // -------------------------------------------------------------
  // 3. Respiratory & Gastrointestinal
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Omeprazole (Prilosec)',
    defaultDosage: '20 mg',
    defaultInstructions: 'Take once daily in the morning 30-60 minutes before breakfast for GERD.',
    therapeuticClass: 'Gastrointestinal / PPI',
    defaultSchedule: '07:30 AM',
  ),
  MaintenanceMedicationPreset(
    name: 'Montelukast (Singulair)',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take once daily in the evening for asthma and allergic rhinitis maintenance.',
    therapeuticClass: 'Respiratory / Leukotriene Inhibitor',
    defaultSchedule: '08:00 PM',
  ),
  MaintenanceMedicationPreset(
    name: 'Albuterol Inhaler (Ventolin)',
    defaultDosage: '90 mcg (2 Puffs)',
    defaultInstructions: 'Inhale 2 puffs every 4-6 hours as required for shortness of breath or wheezing.',
    therapeuticClass: 'Respiratory / Bronchodilator',
    defaultSchedule: 'Every 6 Hours',
  ),

  // -------------------------------------------------------------
  // 4. High-Risk, Narrow Therapeutic Index & Analgesics (ISMP & WHO)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Cetirizine 10mg',
    defaultDosage: '1 Tablet (10 mg)',
    defaultInstructions: 'Take once daily with water. Strictly do not exceed 1 tablet per day.',
    therapeuticClass: 'Antihistamine / Allergy',
    defaultSchedule: '08:00 PM',
    isHighRisk: true,
    emergencySafetyInfo:
        'DO NOT EXCEED 1 TABLET (10mg) IN 24 HOURS. Overdose causes extreme drowsiness, tachycardia, urinary retention, and CNS depression.',
  ),
  MaintenanceMedicationPreset(
    name: 'Warfarin (Coumadin)',
    defaultDosage: '2 mg',
    defaultInstructions: 'Take once daily in evening. Strictly adhere to schedule and routine INR blood tests.',
    therapeuticClass: 'High-Alert Anticoagulant',
    defaultSchedule: '06:00 PM',
    isHighRisk: true,
    emergencySafetyInfo:
        'HIGH OVERDOSE BLEEDING RISK: Narrow therapeutic index. Risk of severe internal hemorrhage. Seek emergency care immediately if double-dosed.',
  ),
  MaintenanceMedicationPreset(
    name: 'Painkillers (Tramadol 50mg)',
    defaultDosage: '1 Capsule (50 mg)',
    defaultInstructions: 'Take as strictly prescribed. Never crush or double-dose under any circumstances.',
    therapeuticClass: 'High-Alert Opioid Analgesic',
    defaultSchedule: 'Every 8 Hours',
    isHighRisk: true,
    emergencySafetyInfo:
        'STRICT OVERDOSE WARNING: High risk of severe respiratory depression, seizures, and fatal overdose. Never exceed prescribed dose.',
  ),
  MaintenanceMedicationPreset(
    name: 'Painkillers (Oxycodone 5mg)',
    defaultDosage: '1 Tablet (5 mg)',
    defaultInstructions: 'Take strictly as prescribed. Do not consume alcohol or sedatives.',
    therapeuticClass: 'High-Alert Opioid Analgesic',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: true,
    emergencySafetyInfo:
        'CRITICAL OVERDOSE WARNING: Severe risk of fatal respiratory depression and addiction. Administer Naloxone (Narcan) and call 911 if unresponsive.',
  ),
  MaintenanceMedicationPreset(
    name: 'Paracetamol (Acetaminophen 500mg)',
    defaultDosage: '1-2 Tablets (500-1000 mg)',
    defaultInstructions: 'Take every 4-6 hours with water. Do not exceed 4,000 mg within a 24-hour period.',
    therapeuticClass: 'Analgesic / Antipyretic',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    emergencySafetyInfo:
        'MAXIMUM DAILY LIMIT: 4,000 mg in 24 hours. Overdose causes severe, permanent liver toxicity. Seek medical attention immediately if exceeded.',
  ),
];

/// Automatically detects if a medication name corresponds to a high-risk medication
/// and returns the appropriate emergency clinical overdose safety warning.
String? detectEmergencySafetyWarning(String drugName) {
  final lower = drugName.toLowerCase().trim();
  if (lower.isEmpty) return null;

  // 1. Direct match with maintenance presets
  for (final preset in commonMaintenanceMedications) {
    if (preset.isHighRisk && preset.emergencySafetyInfo != null) {
      if (lower.contains(preset.name.toLowerCase().split(' ').first)) {
        return preset.emergencySafetyInfo;
      }
    }
  }

  // 2. Keyword based clinical overdose detection
  if (lower.contains('cetirizine')) {
    return 'DO NOT EXCEED 1 TABLET (10mg) IN 24 HOURS. Overdose causes extreme drowsiness, tachycardia, urinary retention, and CNS depression.';
  } else if (lower.contains('painkiller') ||
      lower.contains('painkillers') ||
      lower.contains('tramadol') ||
      lower.contains('oxycodone') ||
      lower.contains('hydrocodone') ||
      lower.contains('morphine') ||
      lower.contains('codeine') ||
      lower.contains('fentanyl') ||
      lower.contains('methadone')) {
    return 'STRICT OVERDOSE WARNING: High risk of severe respiratory depression, coma, addiction, and fatal overdose. Strictly adhere to schedule. Never take extra doses.';
  } else if (lower.contains('warfarin') || lower.contains('coumadin')) {
    return 'HIGH OVERDOSE BLEEDING RISK: Narrow therapeutic index. Risk of severe internal hemorrhage. Seek emergency care immediately if double-dosed.';
  } else if (lower.contains('digoxin')) {
    return 'CRITICAL TOXICITY RISK: Narrow therapeutic window. Overdose causes lethal cardiac arrhythmias, nausea, vomiting, and visual halos.';
  } else if (lower.contains('insulin')) {
    return 'CRITICAL HYPOGLYCEMIA RISK: Overdose causes life-threatening hypoglycemia, loss of consciousness, and seizures. Measure blood glucose before administering.';
  } else if (lower.contains('lithium')) {
    return 'NARROW THERAPEUTIC INDEX: Overdose leads to tremor, ataxia, renal impairment, and acute lithium toxicity.';
  }

  return null;
}
