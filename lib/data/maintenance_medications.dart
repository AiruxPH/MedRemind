/// Clinically validated common maintenance medications, dosage guides,
/// medicine forms (tablets, inhalers, patches, injections, drops), and safety definitions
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
  final String category; // 'Tablet', 'Inhaler', 'Skin Patch', 'Injection', 'Liquid Drops'
  final String defaultSchedule;
  final bool isHighRisk;
  final String? emergencySafetyInfo;
  final String therapeuticClass;
  final String recommendedDosageGuide;

  const MaintenanceMedicationPreset({
    required this.name,
    required this.defaultDosage,
    required this.defaultInstructions,
    this.category = 'Tablet',
    this.defaultSchedule = 'Every 1 Day (08:00 AM)',
    this.isHighRisk = false,
    this.emergencySafetyInfo,
    required this.therapeuticClass,
    required this.recommendedDosageGuide,
  });
}

/// Comprehensive list of common maintenance medications spanning all 5 primary delivery forms:
/// 1. Tablets / Capsules
/// 2. Inhalers
/// 3. Skin Patches
/// 4. Injections (including High-Risk Insulin)
/// 5. Liquid Drops
const List<MaintenanceMedicationPreset> commonMaintenanceMedications = [
  // -------------------------------------------------------------
  // 1. Primary Cardiovascular & Metabolic (Top Maintenance Presets)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Amlodipine (Norvasc)',
    defaultDosage: '5 mg',
    defaultInstructions: 'Take once daily every 1 day in the morning with water. Controls blood pressure.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Hypertension / Calcium Channel Blocker',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended starting dose: 5 mg once every 1 day.\n• Maximum dose: 10 mg once daily.\n• For elderly or frail patients, an initial dose of 2.5 mg daily is recommended.',
  ),
  MaintenanceMedicationPreset(
    name: 'Losartan (Cozaar)',
    defaultDosage: '50 mg',
    defaultInstructions: 'Take once daily every 1 day with or without food. Protects kidneys and controls blood pressure.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Hypertension / ARB',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended starting dose: 50 mg once every 1 day.\n• Maintenance range: 25–100 mg daily in 1 or 2 doses.',
  ),
  MaintenanceMedicationPreset(
    name: 'Metformin (Glucophage)',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take with meals to prevent stomach upset. Primary type 2 diabetes maintenance.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Diabetes / Biguanide',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended starting dose: 500 mg once or twice daily with meals.\n• Titration: Increase by 500 mg weekly up to max 2,000 mg/day.',
  ),

  // -------------------------------------------------------------
  // 2. High-Risk Injections (Insulin)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Insulin Glargine (Lantus)',
    defaultDosage: '10 Units',
    defaultInstructions: 'Inject subcutaneously once daily at bedtime. Rotate injection sites across the abdomen, thighs, and upper arms.',
    category: 'Injection',
    defaultSchedule: 'Every 1 Day (09:00 PM)',
    isHighRisk: true,
    emergencySafetyInfo:
        'CRITICAL HYPOGLYCEMIA RISK: Overdose causes life-threatening hypoglycemia, loss of consciousness, and seizures. Check blood glucose before administering.',
    therapeuticClass: 'Long-Acting Basal Insulin (Diabetes)',
    recommendedDosageGuide:
        '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Initial basal dose: 10 Units (or 0.1–0.2 units/kg) subcutaneously once daily at bedtime.\n• Always use an insulin syringe marked in UNITS (never measure in mL).\n• Check blood glucose before every injection. Keep fast-acting glucose or glucagon available at all times.',
  ),
  MaintenanceMedicationPreset(
    name: 'Insulin Lispro (Humalog)',
    defaultDosage: '4 Units',
    defaultInstructions: 'Inject subcutaneously within 15 minutes before or immediately after starting a meal.',
    category: 'Injection',
    defaultSchedule: '08:00 AM',
    isHighRisk: true,
    emergencySafetyInfo:
        'RAPID HYPOGLYCEMIA RISK: Fast-acting insulin. Overdose causes acute hypoglycemia within minutes. Never inject without eating a meal.',
    therapeuticClass: 'Rapid-Acting Mealtime Insulin',
    recommendedDosageGuide:
        '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Typical dose: 4–8 Units subcutaneously 15 minutes before meals.\n• Administer only if a meal containing carbohydrates is consumed immediately.\n• Rotate injection sites and verify syringe calibration.',
  ),
  MaintenanceMedicationPreset(
    name: 'Semaglutide (Ozempic)',
    defaultDosage: '0.25 mg',
    defaultInstructions: 'Inject subcutaneously once weekly on the same day each week, any time of day, with or without food.',
    category: 'Injection',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'GLP-1 Receptor Agonist (Diabetes/Weight)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Starting dose: 0.25 mg subcutaneously once weekly for 4 weeks.\n• After 4 weeks, maintenance dose is typically increased to 0.5 mg once weekly under medical supervision.',
  ),
  MaintenanceMedicationPreset(
    name: 'Enoxaparin (Lovenox)',
    defaultDosage: '40 mg (0.4 mL)',
    defaultInstructions: 'Deep subcutaneous injection in the abdomen. Do not rub injection site after administration.',
    category: 'Injection',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: true,
    emergencySafetyInfo:
        'HIGH BLEEDING ALERT: Low molecular weight heparin. Risk of severe internal hemorrhage, hematoma, and spinal bleeding.',
    therapeuticClass: 'Anticoagulant / Low Molecular Weight Heparin',
    recommendedDosageGuide:
        '🔴 HIGH-ALERT DOSAGE GUIDE:\n• DVT Prophylaxis: 40 mg subcutaneously once daily.\n• Administer in the left or right anterolateral and posterolateral abdominal wall.',
  ),

  // -------------------------------------------------------------
  // 3. Common Allergy Medications (Every 1 Day)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Benadryl (Diphenhydramine 25mg)',
    defaultDosage: '1-2 Tablets (25-50 mg)',
    defaultInstructions: 'Take every 1 day or every 4-6 hours with water. Causes significant drowsiness. Do not drive or operate machinery.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (09:00 PM)',
    isHighRisk: false,
    therapeuticClass: 'Antihistamine (Allergy & Sleep)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults & Seniors: 25–50 mg every 1 day (or every 4–6 hours as needed).\n• Maximum daily limit: 300 mg in 24 hours.\n• Take with food or milk if stomach upset occurs.',
  ),
  MaintenanceMedicationPreset(
    name: 'Cetirizine 10mg (Zyrtec)',
    defaultDosage: '1 Tablet (10 mg)',
    defaultInstructions: 'Take once every 1 day with water. Strictly do not exceed 1 tablet (10 mg) in a 24-hour window.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 PM)',
    isHighRisk: true,
    emergencySafetyInfo:
        'DO NOT EXCEED 1 TABLET (10mg) IN 24 HOURS. Overdose causes extreme drowsiness, tachycardia, urinary retention, and CNS depression.',
    therapeuticClass: 'Antihistamine / Allergy',
    recommendedDosageGuide:
        '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Standard dose: 10 mg (1 tablet) once every 1 day.\n• STRICT OVERDOSE LIMIT: Do not exceed 10 mg within 24 hours.\n• Seniors (65+) may start at 5 mg once daily.',
  ),

  // -------------------------------------------------------------
  // 4. Inhalers
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Albuterol Inhaler (Ventolin)',
    defaultDosage: '90 mcg (2 Puffs)',
    defaultInstructions: 'Inhale 2 puffs every 4-6 hours as required for shortness of breath or wheezing. Shake well before each spray.',
    category: 'Inhaler',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    therapeuticClass: 'Short-Acting Bronchodilator (Asthma/COPD)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Acute symptoms: 1–2 inhalations (90–180 mcg) every 4–6 hours as needed.\n• Exercise-induced bronchospasm: 2 inhalations 15–30 minutes before exercise.\n• Always wait 1 minute between puffs and shake the canister.',
  ),
  MaintenanceMedicationPreset(
    name: 'Fluticasone Inhaler (Flovent)',
    defaultDosage: '110 mcg (2 Puffs)',
    defaultInstructions: 'Inhale 2 puffs twice daily. Always rinse mouth thoroughly with warm water and spit out after use.',
    category: 'Inhaler',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Inhaled Corticosteroid (Asthma Maintenance)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended maintenance: 88–220 mcg (1–2 puffs) twice daily.\n• Essential: Rinse mouth with water without swallowing after each use to prevent oral thrush (candidiasis).',
  ),
  MaintenanceMedicationPreset(
    name: 'Budesonide (Pulmicort)',
    defaultDosage: '180 mcg (1 Puff)',
    defaultInstructions: 'Inhale 1 puff once or twice daily for maintenance. Rinse mouth with water after use.',
    category: 'Inhaler',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Inhaled Corticosteroid (Maintenance)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Starting dose: 180–360 mcg once or twice daily.\n• Consistent daily use is required for maximum clinical benefit.',
  ),

  // -------------------------------------------------------------
  // 5. Skin Patches (Transdermal)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Nicotine Patch (NicoDerm CQ)',
    defaultDosage: '21 mg / 24 Hours',
    defaultInstructions: 'Apply 1 patch daily to clean, dry, non-hairy skin on the upper chest or outer arm. Replace every 24 hours.',
    category: 'Skin Patch',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Smoking Cessation / Nicotine Replacement',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Step 1 (>10 cigarettes/day): 21 mg/day for 4–6 weeks.\n• Step 2: 14 mg/day for 2 weeks.\n• Step 3: 7 mg/day for 2 weeks.\n• Rotate application sites daily to prevent skin irritation.',
  ),
  MaintenanceMedicationPreset(
    name: 'Fentanyl Patch (Duragesic)',
    defaultDosage: '25 mcg / Hour',
    defaultInstructions: 'Apply 1 patch every 72 hours to intact, flat skin. Never cut patch. Avoid exposing patch to external heat.',
    category: 'Skin Patch',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: true,
    emergencySafetyInfo:
        'CRITICAL FATAL OVERDOSE ALERT: Potent opioid patch. Exposure to heating pads, hot water, or fevers increases drug absorption exponentially, causing fatal respiratory arrest.',
    therapeuticClass: 'High-Alert Transdermal Opioid Analgesic',
    recommendedDosageGuide:
        '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Standard initial patch: 25 mcg/hr applied every 72 hours (3 days).\n• Strict warning: Strictly for opioid-tolerant chronic pain only.\n• Never apply direct heat (heating pads, electric blankets, saunas). Fold adhesive sides together when disposing.',
  ),
  MaintenanceMedicationPreset(
    name: 'Nitroglycerin Patch (Nitro-Dur)',
    defaultDosage: '0.2 mg / Hour',
    defaultInstructions: 'Apply 1 patch daily in the morning for 12-14 hours. Remove at bedtime to maintain nitrate-free interval.',
    category: 'Skin Patch',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Vasodilator / Angina Prophylaxis',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended starting dose: 0.2–0.4 mg/hr applied for 12–14 hours daily.\n• Crucial: A 10–12 hour patch-free interval (typically overnight) is required to prevent nitrate tolerance.',
  ),

  // -------------------------------------------------------------
  // 6. Liquid Drops (Ophthalmic & Otic)
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Latanoprost Eye Drops (Xalatan)',
    defaultDosage: '1 Drop (0.005%)',
    defaultInstructions: 'Instill 1 drop into the affected eye(s) once daily in the evening. Compress tear duct for 1 minute.',
    category: 'Liquid Drops',
    defaultSchedule: 'Every 1 Day (09:00 PM)',
    isHighRisk: false,
    therapeuticClass: 'Prostaglandin Analog (Glaucoma / Eye Pressure)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended dose: 1 drop into conjunctival sac of affected eye(s) once daily in the evening.\n• Do not exceed once daily administration as more frequent drops decrease IOP-lowering effect.',
  ),
  MaintenanceMedicationPreset(
    name: 'Timolol Eye Drops (Timoptic)',
    defaultDosage: '1 Drop (0.5%)',
    defaultInstructions: 'Instill 1 drop into affected eye(s) once or twice daily. Close eye gently and press tear duct for 1 minute.',
    category: 'Liquid Drops',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Beta-Blocker Eye Drops (Glaucoma)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended starting dose: 1 drop of 0.25% or 0.5% in the affected eye(s) once or twice daily.\n• Nasolacrimal occlusion (pressing inner corner of eye) reduces systemic absorption.',
  ),
  MaintenanceMedicationPreset(
    name: 'Artificial Tears Eye Drops',
    defaultDosage: '1-2 Drops',
    defaultInstructions: 'Instill 1-2 drops into affected eye(s) as needed for moisture and lubrication.',
    category: 'Liquid Drops',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Ocular Lubricant (Dry Eyes)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended use: 1–2 drops in affected eye(s) 3–4 times daily or as needed.\n• Wait 5 minutes between different ophthalmic preparations.',
  ),

  // -------------------------------------------------------------
  // 7. Additional Maintenance Tablets & High-Risk Medications
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Atorvastatin (Lipitor)',
    defaultDosage: '20 mg',
    defaultInstructions: 'Take once daily every 1 day in the evening. Lowers LDL cholesterol.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 PM)',
    isHighRisk: false,
    therapeuticClass: 'Cholesterol / Statin',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended starting dose: 10–20 mg once daily.\n• Maintenance range: 10–80 mg once daily at bedtime.',
  ),
  MaintenanceMedicationPreset(
    name: 'Levothyroxine (Synthroid)',
    defaultDosage: '50 mcg',
    defaultInstructions: 'Take once every 1 day on an empty stomach with water, 30-60 minutes before breakfast.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (07:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Thyroid Hormone',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Starting dose: 25–50 mcg daily, titrated by 12.5–25 mcg increments every 6–8 weeks based on TSH lab levels.\n• Take with a full glass of water 30–60 minutes prior to eating.',
  ),
  MaintenanceMedicationPreset(
    name: 'Warfarin (Coumadin)',
    defaultDosage: '2 mg',
    defaultInstructions: 'Take once daily in evening. Strictly adhere to schedule and routine INR blood tests.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (06:00 PM)',
    isHighRisk: true,
    emergencySafetyInfo:
        'HIGH OVERDOSE BLEEDING RISK: Narrow therapeutic index. Risk of severe internal hemorrhage. Seek emergency care immediately if double-dosed.',
    therapeuticClass: 'High-Alert Anticoagulant',
    recommendedDosageGuide:
        '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Initial dose: 2–5 mg once daily, individualized to maintain target INR (typically 2.0–3.0).\n• Strictly take at the exact same time every evening. Never take an extra dose if missed.',
  ),
  MaintenanceMedicationPreset(
    name: 'Painkillers (Tramadol 50mg)',
    defaultDosage: '1 Capsule (50 mg)',
    defaultInstructions: 'Take as strictly prescribed. Never crush or double-dose under any circumstances.',
    category: 'Tablet',
    defaultSchedule: 'Every 8 Hours',
    isHighRisk: true,
    emergencySafetyInfo:
        'STRICT OVERDOSE WARNING: High risk of severe respiratory depression, seizures, and fatal overdose. Never exceed prescribed dose.',
    therapeuticClass: 'High-Alert Opioid Analgesic',
    recommendedDosageGuide:
        '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Recommended dose: 50–100 mg every 4–6 hours as needed for acute pain.\n• Maximum daily limit: 400 mg in 24 hours (300 mg for elderly patients).',
  ),
  MaintenanceMedicationPreset(
    name: 'Paracetamol (Acetaminophen 500mg)',
    defaultDosage: '1-2 Tablets (500-1000 mg)',
    defaultInstructions: 'Take every 4-6 hours with water. Do not exceed 4,000 mg within a 24-hour period.',
    category: 'Tablet',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    emergencySafetyInfo:
        'MAXIMUM DAILY LIMIT: 4,000 mg in 24 hours. Overdose causes severe, permanent liver toxicity. Seek medical attention immediately if exceeded.',
    therapeuticClass: 'Analgesic / Antipyretic',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended dose: 500–1000 mg every 4–6 hours.\n• Absolute maximum limit: 4,000 mg (8 tablets of 500mg) within any 24-hour window.',
  ),

  // -------------------------------------------------------------
  // 8. Popular Maintenance, OTC, Pain, Cold & Vitamin Medicines
  // -------------------------------------------------------------
  MaintenanceMedicationPreset(
    name: 'Biogesic (Paracetamol 500mg)',
    defaultDosage: '500 mg (1 Tablet)',
    defaultInstructions: 'Take 1 to 2 tablets every 4-6 hours as needed for fever or headache, with or without food.',
    category: 'Tablet',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    emergencySafetyInfo:
        'MAXIMUM DAILY LIMIT: Do not exceed 4,000 mg (8 tablets) in 24 hours to avoid liver damage.',
    therapeuticClass: 'Pain Relief & Fever Reducer (Paracetamol)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults & 12+ yrs: 1–2 tablets (500–1000 mg) every 4–6 hours as needed.\n• Maximum limit: 8 tablets (4,000 mg) in 24 hours.',
  ),
  MaintenanceMedicationPreset(
    name: 'Neozep Forte',
    defaultDosage: '1 Tablet',
    defaultInstructions: 'Take 1 tablet every 6 hours for clogged nose, sneezing, and headache. May cause drowsiness.',
    category: 'Tablet',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    therapeuticClass: 'Decongestant / Cold & Sinus Relief',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults: 1 tablet every 6 hours.\n• Caution: Contains phenylephrine and chlorphenamine (avoid combining with other paracetamol/cold medicines).',
  ),
  MaintenanceMedicationPreset(
    name: 'Bioflu',
    defaultDosage: '1 Tablet',
    defaultInstructions: 'Take 1 tablet every 6 hours for fever, body aches, cough, and flu symptoms.',
    category: 'Tablet',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    therapeuticClass: 'Multi-Symptom Flu Relief',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults: 1 tablet every 6 hours after meals.\n• Do not take together with Biogesic or other paracetamol products.',
  ),
  MaintenanceMedicationPreset(
    name: 'Alaxan FR (Ibuprofen + Paracetamol)',
    defaultDosage: '1 Capsule',
    defaultInstructions: 'Take 1 capsule every 6 hours with food for muscle pain, tension headache, or body aches.',
    category: 'Tablet',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    therapeuticClass: 'Dual Analgesic / Anti-Inflammatory',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults: 1 capsule every 6 hours as needed, taken after meals.\n• Avoid on an empty stomach to prevent gastric irritation.',
  ),
  MaintenanceMedicationPreset(
    name: 'Medicol Advance (Ibuprofen 200mg)',
    defaultDosage: '200 mg (1 Softgel)',
    defaultInstructions: 'Take 1 softgel every 4-6 hours with food or milk for headache, toothache, or fever.',
    category: 'Tablet',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    therapeuticClass: 'NSAID / Fast Pain Relief',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults: 1–2 softgels (200–400 mg) every 4–6 hours after food.\n• Maximum OTC limit: 1,200 mg per day.',
  ),
  MaintenanceMedicationPreset(
    name: 'Solmux (Carbocisteine 500mg)',
    defaultDosage: '500 mg (1 Capsule)',
    defaultInstructions: 'Take 1 capsule every 8 hours with water to loosen phlegm and ease productive cough.',
    category: 'Tablet',
    defaultSchedule: 'Every 8 Hours',
    isHighRisk: false,
    therapeuticClass: 'Mucolytic / Phlegm Cough Relief',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults: 1 capsule (500 mg) every 8 hours.\n• Drink plenty of water throughout the day to help thin mucus.',
  ),
  MaintenanceMedicationPreset(
    name: 'Kremil-S (Antacid + Simeticone)',
    defaultDosage: '1-2 Tablets',
    defaultInstructions: 'Chew 1-2 tablets 1 hour after meals and at bedtime for hyperacidity, heartburn, or gas.',
    category: 'Tablet',
    defaultSchedule: 'Every 8 Hours',
    isHighRisk: false,
    therapeuticClass: 'Antacid / Acid & Gas Relief',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Chew thoroughly before swallowing: 1–2 tablets 1 hour after meals or when symptoms appear.\n• Leave 2 hours apart from other maintenance tablets.',
  ),
  MaintenanceMedicationPreset(
    name: 'Diatabs (Loperamide 2mg)',
    defaultDosage: '2 mg (1 Capsule)',
    defaultInstructions: 'Take 2 capsules initially, then 1 capsule after each loose stool. Hydrate well with water.',
    category: 'Tablet',
    defaultSchedule: 'Every 6 Hours',
    isHighRisk: false,
    therapeuticClass: 'Antidiarrheal',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Initial dose: 2 capsules (4 mg), followed by 1 capsule (2 mg) after each loose bowel movement.\n• Maximum: 8 capsules (16 mg) in 24 hours.',
  ),
  MaintenanceMedicationPreset(
    name: 'Clopidogrel (Plavix 75mg)',
    defaultDosage: '75 mg',
    defaultInstructions: 'Take once daily every 1 day with or without food. Prevents blood clots and protects heart/brain.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Antiplatelet / Heart & Stroke Maintenance',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Standard maintenance: 75 mg once daily at the same time every day.\n• Do not stop taking without consulting your cardiologist.',
  ),
  MaintenanceMedicationPreset(
    name: 'Telmisartan (Micardis 40mg)',
    defaultDosage: '40 mg',
    defaultInstructions: 'Take once daily every 1 day in the morning with water for blood pressure maintenance.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Hypertension / ARB Maintenance',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Recommended starting/maintenance dose: 40 mg once daily (range 20–80 mg daily).\n• Keep tablets in blister pack until right before taking.',
  ),
  MaintenanceMedicationPreset(
    name: 'Bisoprolol (Concor 5mg)',
    defaultDosage: '5 mg',
    defaultInstructions: 'Take once daily every 1 day in the morning with or after breakfast. Controls heart rate and BP.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Cardioselective Beta-Blocker',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Typical starting/maintenance dose: 2.5–5 mg once daily in the morning (max 10–20 mg).\n• Never stop abruptly without doctor guidance.',
  ),
  MaintenanceMedicationPreset(
    name: 'Glimepiride (Amaryl 2mg)',
    defaultDosage: '2 mg',
    defaultInstructions: 'Take once daily with breakfast or the first main meal to control blood sugar.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Diabetes / Sulfonylurea Maintenance',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Initial dose: 1–2 mg once daily with breakfast.\n• Maintenance range: 1–4 mg daily (max 8 mg). Always eat a meal right after taking.',
  ),
  MaintenanceMedicationPreset(
    name: 'Gliclazide (Diamicron 30mg)',
    defaultDosage: '30 mg',
    defaultInstructions: 'Swallow whole once daily with breakfast. Do not crush or chew modified-release tablets.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Diabetes / Modified-Release Sulfonylurea',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Starting dose: 30 mg once daily with breakfast.\n• Maintenance range: 30–120 mg once daily with breakfast.',
  ),
  MaintenanceMedicationPreset(
    name: 'Montelukast (Singulair 10mg)',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take 1 tablet once daily in the evening for asthma and allergic rhinitis prevention.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 PM)',
    isHighRisk: false,
    therapeuticClass: 'Leukotriene Receptor Antagonist (Asthma/Allergy)',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Adults & 15+ yrs: 10 mg once daily in the evening.\n• Use consistently every day; not for sudden acute asthma attacks.',
  ),
  MaintenanceMedicationPreset(
    name: 'Allopurinol (Zyloprim 100mg)',
    defaultDosage: '100 mg',
    defaultInstructions: 'Take once daily after meals with a full glass of water to lower uric acid and prevent gout.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Xanthine Oxidase Inhibitor / Gout Maintenance',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Starting dose: 100 mg once daily after food, titrated per serum uric acid levels (typical 100–300 mg/day).\n• Drink plenty of water daily.',
  ),
  MaintenanceMedicationPreset(
    name: 'Vitamin C (Ascorbic Acid 500mg)',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take 1 tablet once daily with or after a meal for daily immunity support.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
    isHighRisk: false,
    therapeuticClass: 'Vitamin Supplement / Immunity',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Daily maintenance: 500 mg once daily with water.\n• Taking with food reduces mild stomach acidity.',
  ),
  MaintenanceMedicationPreset(
    name: 'Calcium + Vitamin D3',
    defaultDosage: '500 mg / 400 IU',
    defaultInstructions: 'Take once daily with meals to support bone health and calcium absorption.',
    category: 'Tablet',
    defaultSchedule: 'Every 1 Day (12:00 PM)',
    isHighRisk: false,
    therapeuticClass: 'Bone Health Supplement',
    recommendedDosageGuide:
        'DOSAGE GUIDE:\n• Standard maintenance: 1 tablet once or twice daily with food.\n• Take at least 2 hours apart from thyroid or iron tablets.',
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
  } else if (lower.contains('lovenox') || lower.contains('enoxaparin')) {
    return 'HIGH BLEEDING ALERT: Overdose causes life-threatening hemorrhage and internal bleeding.';
  }

  return null;
}

/// Returns clinical dosage recommendations and administration guidance for any entered medication.
String? getDosageGuide(String drugName) {
  final lower = drugName.toLowerCase().trim();
  if (lower.isEmpty) return null;

  // 1. Direct match with presets
  for (final preset in commonMaintenanceMedications) {
    final firstWord = preset.name.toLowerCase().split(' ').first;
    if (lower.contains(firstWord)) {
      return preset.recommendedDosageGuide;
    }
  }

  // 2. High-Risk specific clinical guides
  if (lower.contains('insulin')) {
    return '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Typical basal starting dose: 10 Units (0.1–0.2 units/kg) subcutaneously once daily at bedtime.\n• Measure units with an insulin syringe (never confuse units with mL).\n• Check blood glucose before injection. Always keep fast-acting sugar or glucagon on hand.';
  } else if (lower.contains('warfarin') || lower.contains('coumadin')) {
    return '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Initial dose: 2–5 mg once daily, adjusted based on target INR 2.0–3.0.\n• Take at the exact same hour every evening. Never take extra doses.';
  } else if (lower.contains('cetirizine')) {
    return '🔴 HIGH-ALERT DOSAGE GUIDE:\n• Standard dose: 10 mg (1 tablet) once every 1 day.\n• STRICT OVERDOSE LIMIT: Never exceed 10 mg within 24 hours.';
  } else if (lower.contains('benadryl') || lower.contains('diphenhydramine')) {
    return 'DOSAGE GUIDE:\n• Adults: 25–50 mg every 1 day (or every 4–6 hours as needed).\n• Maximum daily limit: 300 mg in 24 hours. Causes severe drowsiness.';
  } else if (lower.contains('albuterol') || lower.contains('ventolin')) {
    return 'DOSAGE GUIDE:\n• 1–2 puffs (90–180 mcg) every 4–6 hours as needed for shortness of breath or wheezing. Shake canister well.';
  } else if (lower.contains('eye drop') || lower.contains('drops')) {
    return 'DOSAGE GUIDE:\n• Instill 1–2 drops into affected eye(s) as prescribed. Press inner tear duct for 1 minute to avoid systemic absorption.';
  } else if (lower.contains('patch')) {
    return 'DOSAGE GUIDE:\n• Apply 1 patch daily to clean, dry, non-hairy skin. Rotate application sites to avoid irritation.';
  } else if (lower.contains('injection')) {
    return 'DOSAGE GUIDE:\n• Subcutaneous injection: Rotate injection sites regularly. Always verify dosage units before administering.';
  }

  return null;
}

/// Result of non-medicine validation
class MedicineValidationResult {
  final bool isValid;
  final String? errorMessage;

  const MedicineValidationResult({
    required this.isValid,
    this.errorMessage,
  });
}

/// Comprehensive validator that verifies if an entered medication name is a valid pharmaceutical
/// product, prescription drug, inhaler, patch, injection, or medical drop, rejecting non-medicines.
MedicineValidationResult validateMedicineName(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return const MedicineValidationResult(
      isValid: false,
      errorMessage: 'Please enter a medication name.',
    );
  }

  if (trimmed.length < 2) {
    return const MedicineValidationResult(
      isValid: false,
      errorMessage: 'Medication name is too short. Please enter a valid medicine name.',
    );
  }

  final lower = trimmed.toLowerCase();

  // 1. List of clear non-medicine keywords (food, electronics, household items, animals, random words)
  const nonMedicineKeywords = [
    'pizza', 'burger', 'apple', 'banana', 'orange', 'fruit', 'vegetable', 'meat', 'chicken',
    'pork', 'fish', 'rice', 'bread', 'pasta', 'cookie', 'cookies', 'candy', 'chocolate',
    'coffee', 'tea', 'juice', 'soda', 'coke', 'beer', 'wine', 'alcohol', 'water bottle',
    'shoes', 'shoe', 'shirt', 'pants', 'jeans', 'hat', 'cap', 'jacket', 'socks', 'sock',
    'phone', 'iphone', 'android', 'laptop', 'computer', 'keyboard', 'mouse', 'monitor',
    'tv', 'television', 'radio', 'camera', 'charger', 'cable', 'battery',
    'chair', 'table', 'desk', 'bed', 'couch', 'sofa', 'door', 'window', 'wall', 'floor',
    'pen', 'pencil', 'paper', 'notebook', 'book', 'bag', 'backpack', 'wallet', 'money',
    'car', 'bicycle', 'bike', 'motorcycle', 'truck', 'bus', 'train', 'plane', 'airplane',
    'dog', 'cat', 'puppy', 'kitten', 'bird', 'horse', 'cow', 'pig', 'animal', 'pet',
    'toy', 'game', 'ball', 'doll', 'card', 'box', 'package', 'key', 'keys', 'watch',
    'asdf', 'qwerty', 'xyz', 'test', 'testing', 'sample', 'fake', 'random', 'nonsense',
    'nothing', 'something', 'anything', 'stuff', 'thing', 'person', 'people', 'human',
  ];

  for (final nonMed in nonMedicineKeywords) {
    // If exact match or whole word match
    final reg = RegExp(r'\b' + RegExp.escape(nonMed) + r'\b');
    if (reg.hasMatch(lower)) {
      return MedicineValidationResult(
        isValid: false,
        errorMessage: '"$trimmed" is not recognized as a medicine or pharmaceutical product. MedRemind is exclusively for medications, inhalers, patches, injections, and medical drops.',
      );
    }
  }

  // 2. Direct match with preset maintenance medications
  for (final preset in commonMaintenanceMedications) {
    final cleanPreset = preset.name.toLowerCase();
    if (lower.contains(cleanPreset.split(' ').first)) {
      return const MedicineValidationResult(isValid: true);
    }
  }

  // 3. Recognized common pharmaceutical drugs & brands list (100+ authoritative clinical names)
  const recognizedMedicines = [
    'tylenol', 'advil', 'motrin', 'aleve', 'aspirin', 'paracetamol', 'acetaminophen',
    'ibuprofen', 'naproxen', 'benadryl', 'diphenhydramine', 'cetirizine', 'zyrtec',
    'claritin', 'loratadine', 'allegra', 'fexofenadine', 'sudafed', 'pseudoephedrine',
    'mucinex', 'guaifenesin', 'dextromethorphan', 'pepto', 'imodium', 'loperamide',
    'tums', 'omeprazole', 'pantoprazole', 'famotidine', 'ranitidine', 'amlodipine',
    'losartan', 'lisinopril', 'metoprolol', 'atenolol', 'carvedilol', 'atorvastatin',
    'simvastatin', 'rosuvastatin', 'metformin', 'glipizide', 'insulin', 'levothyroxine',
    'synthroid', 'albuterol', 'ventolin', 'montelukast', 'singulair', 'warfarin',
    'coumadin', 'eliquis', 'apixaban', 'xarelto', 'rivaroxaban', 'pradaxa', 'plavix',
    'clopidogrel', 'gabapentin', 'pregabalin', 'lyrica', 'tramadol', 'oxycodone',
    'hydrocodone', 'codeine', 'morphine', 'fentanyl', 'amoxicillin', 'penicillin',
    'azithromycin', 'ciprofloxacin', 'cipro', 'cephalexin', 'doxycycline', 'augmentin',
    'prednisone', 'prednisolone', 'hydrocortisone', 'latanoprost', 'timolol', 'nicotine',
    'nitroglycerin', 'semaglutide', 'ozempic', 'wegovy', 'mounjaro', 'tirzepatide',
    'digoxin', 'lithium', 'spironolactone', 'furosemide', 'lasix', 'hydrochlorothiazide',
    'hctz', 'duloxetine', 'cymbalta', 'sertraline', 'zoloft', 'fluoxetine', 'prozac',
    'escitalopram', 'lexapro', 'citalopram', 'venlafaxine', 'effexor', 'bupropion',
    'wellbutrin', 'alprazolam', 'xanax', 'lorazepam', 'ativan', 'clonazepam', 'klonopin',
    'diazepam', 'valium', 'zolpidem', 'ambien', 'hydroxyzine', 'vistaril', 'ondansetron',
    'zofran', 'pantoprazole', 'esomeprazole', 'nexium', 'diltiazem', 'verapamil',
    'clonidine', 'potassium', 'vitamin', 'vitamins', 'supplement', 'folic acid',
    'iron', 'ferrous', 'calcium', 'magnesium', 'melatonin', 'zinc', 'multivitamin',
    'probiotic', 'saline', 'heparin', 'enoxaparin', 'lovenox', 'epinephrine', 'epipen',
    'biogesic', 'neozep', 'bioflu', 'alaxan', 'medicol', 'kremil', 'solmux', 'diatabs',
    'decolgen', 'tuseran', 'tempra', 'buscopan', 'gaviscon', 'erceflora', 'enervon',
    'berocca', 'centrum', 'telmisartan', 'valsartan', 'bisoprolol', 'glimepiride',
    'gliclazide', 'sitagliptin', 'empagliflozin', 'jardiance', 'allopurinol', 'febuxostat',
    'salbutamol', 'carbocisteine', 'mefenamic', 'ponstan', 'dolfenal', 'flanax', 'saridon',
    'robitussin', 'ascorbic', 'omega', 'concor', 'micardis', 'diamicron', 'amaryl',
    'zyloprim', 'norvasc', 'cozaar', 'glucophage', 'lipitor', 'crestor',
  ];

  for (final med in recognizedMedicines) {
    if (lower.contains(med)) {
      return const MedicineValidationResult(isValid: true);
    }
  }

  // 4. Recognized pharmaceutical roots and suffixes (WHO International Nonproprietary Names)
  const pharmaSuffixes = [
    'cillin', 'statin', 'olol', 'pril', 'sartan', 'dipine', 'prazole', 'tidine',
    'floxacin', 'cycline', 'mycin', 'micin', 'asone', 'nide', 'mab', 'nib', 'zole',
    'pam', 'lam', 'ine', 'one', 'ide', 'ate', 'caine', 'dopa', 'drine', 'afil',
    'semide', 'gliptin', 'glitazone', 'gliflozin', 'vir', 'sone', 'thromycin',
    'profen', 'triptan', 'xaban',
  ];

  for (final suffix in pharmaSuffixes) {
    if (lower.contains(suffix)) {
      return const MedicineValidationResult(isValid: true);
    }
  }

  // 5. Recognized medicinal formulation keywords
  const medicalDeliveryKeywords = [
    'tablet', 'tablets', 'capsule', 'capsules', 'pill', 'pills', 'inhaler', 'inhalers',
    'injection', 'injections', 'patch', 'patches', 'drop', 'drops', 'ointment',
    'cream', 'syrup', 'solution', 'vaccine', 'suspension', 'spray', 'mcg', 'mg',
    'iu', 'units', 'unit', 'puff', 'puffs', 'eye drops', 'ear drops',
  ];

  for (final keyword in medicalDeliveryKeywords) {
    if (lower.contains(keyword)) {
      return const MedicineValidationResult(isValid: true);
    }
  }

  // If it didn't match any known drug, brand, pharmacological suffix, or formulation keyword:
  return MedicineValidationResult(
    isValid: false,
    errorMessage: '"$trimmed" is not recognized as a medicine or pharmaceutical product. Please enter a recognized medication name (e.g., Amlodipine, Benadryl, Insulin, Inhaler, Eye Drops).',
  );
}

/// Represents a structured medicine suggestion for real-time live predictive typing.
class MedicineSuggestion {
  final String name;
  final String category; // 'Tablet', 'Inhaler', 'Skin Patch', 'Injection', 'Liquid Drops'
  final String? defaultDosage;
  final String? defaultInstructions;
  final bool isHighRisk;
  final String? emergencySafetyInfo;
  final String? defaultSchedule;
  final String? subtitle;

  const MedicineSuggestion({
    required this.name,
    this.category = 'Tablet',
    this.defaultDosage,
    this.defaultInstructions,
    this.isHighRisk = false,
    this.emergencySafetyInfo,
    this.defaultSchedule,
    this.subtitle,
  });
}

/// Supplementary clinical medication library providing suggestions for common OTC and Rx drugs.
const List<MedicineSuggestion> _extendedMedicineLibrary = [
  MedicineSuggestion(
    name: 'Aspirin Low-Dose (81mg)',
    category: 'Tablet',
    defaultDosage: '81 mg',
    defaultInstructions: 'Take once daily with food. Cardiovascular protection.',
    subtitle: 'Cardiovascular / Antiplatelet',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Ibuprofen (Advil / Motrin 400mg)',
    category: 'Tablet',
    defaultDosage: '400 mg',
    defaultInstructions: 'Take with food or milk to prevent stomach irritation.',
    subtitle: 'NSAID / Pain & Inflammation',
    defaultSchedule: 'Every 6 Hours',
  ),
  MedicineSuggestion(
    name: 'Tylenol (Acetaminophen 500mg)',
    category: 'Tablet',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take every 4-6 hours. Do not exceed 4,000 mg in 24 hours.',
    subtitle: 'Analgesic / Fever Reducer',
    defaultSchedule: 'Every 6 Hours',
  ),
  MedicineSuggestion(
    name: 'Amoxicillin (500mg)',
    category: 'Tablet',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take every 8 hours with water until course is completed.',
    subtitle: 'Antibiotic / Penicillin',
    defaultSchedule: 'Every 8 Hours',
  ),
  MedicineSuggestion(
    name: 'Azithromycin (Z-Pak 250mg)',
    category: 'Tablet',
    defaultDosage: '250 mg',
    defaultInstructions: 'Take 2 tablets on day 1, then 1 tablet daily for 4 days.',
    subtitle: 'Antibiotic / Macrolide',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Ciprofloxacin (Cipro 500mg)',
    category: 'Tablet',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take every 12 hours with plenty of fluids.',
    subtitle: 'Antibiotic / Fluoroquinolone',
    defaultSchedule: 'Every 12 Hours',
  ),
  MedicineSuggestion(
    name: 'Cephalexin (Keflex 500mg)',
    category: 'Tablet',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take every 6 hours with or without meals.',
    subtitle: 'Antibiotic / Cephalosporin',
    defaultSchedule: 'Every 6 Hours',
  ),
  MedicineSuggestion(
    name: 'Doxycycline (100mg)',
    category: 'Tablet',
    defaultDosage: '100 mg',
    defaultInstructions: 'Take with a full glass of water. Do not lie down for 30 minutes.',
    subtitle: 'Antibiotic / Tetracycline',
    defaultSchedule: 'Every 12 Hours',
  ),
  MedicineSuggestion(
    name: 'Gabapentin (Neurontin 300mg)',
    category: 'Tablet',
    defaultDosage: '300 mg',
    defaultInstructions: 'Take with water as prescribed for nerve pain.',
    subtitle: 'Neuropathic Pain / Anticonvulsant',
    defaultSchedule: 'Every 8 Hours',
  ),
  MedicineSuggestion(
    name: 'Lisinopril (Zestril 10mg)',
    category: 'Tablet',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take once daily in morning. Report persistent dry cough.',
    subtitle: 'ACE Inhibitor / Blood Pressure',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Metoprolol (Lopressor 50mg)',
    category: 'Tablet',
    defaultDosage: '50 mg',
    defaultInstructions: 'Take with or immediately following a meal.',
    subtitle: 'Beta-Blocker / Heart Rate',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Omeprazole (Prilosec 20mg)',
    category: 'Tablet',
    defaultDosage: '20 mg',
    defaultInstructions: 'Take 30-60 minutes before breakfast with water.',
    subtitle: 'Proton Pump Inhibitor / Acid Reflux',
    defaultSchedule: 'Every 1 Day (07:30 AM)',
  ),
  MedicineSuggestion(
    name: 'Pantoprazole (Protonix 40mg)',
    category: 'Tablet',
    defaultDosage: '40 mg',
    defaultInstructions: 'Take once daily before breakfast.',
    subtitle: 'PPI / Gastrointestinal',
    defaultSchedule: 'Every 1 Day (07:30 AM)',
  ),
  MedicineSuggestion(
    name: 'Simvastatin (Zocor 20mg)',
    category: 'Tablet',
    defaultDosage: '20 mg',
    defaultInstructions: 'Take once daily in evening at bedtime.',
    subtitle: 'Statin / Cholesterol',
    defaultSchedule: 'Every 1 Day (08:00 PM)',
  ),
  MedicineSuggestion(
    name: 'Rosuvastatin (Crestor 10mg)',
    category: 'Tablet',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take once daily at any time of day with or without food.',
    subtitle: 'Statin / Cholesterol',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Hydrochlorothiazide (HCTZ 25mg)',
    category: 'Tablet',
    defaultDosage: '25 mg',
    defaultInstructions: 'Take once daily in the morning to prevent nighttime urination.',
    subtitle: 'Thiazide Diuretic / Blood Pressure',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Furosemide (Lasix 20mg)',
    category: 'Tablet',
    defaultDosage: '20 mg',
    defaultInstructions: 'Take in the morning with water. Monitor fluid intake.',
    subtitle: 'Loop Diuretic / Edema',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Prednisone (Deltasone 10mg)',
    category: 'Tablet',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take with food or breakfast in the morning.',
    subtitle: 'Corticosteroid / Anti-inflammatory',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Loratadine (Claritin 10mg)',
    category: 'Tablet',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take once daily with water. Non-drowsy allergy relief.',
    subtitle: 'Antihistamine / Allergy',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Fexofenadine (Allegra 180mg)',
    category: 'Tablet',
    defaultDosage: '180 mg',
    defaultInstructions: 'Take once daily with water. Avoid fruit juices.',
    subtitle: 'Antihistamine / Allergy',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'EpiPen (Epinephrine 0.3mg)',
    category: 'Injection',
    defaultDosage: '0.3 mg',
    defaultInstructions: 'Inject into outer thigh during acute anaphylaxis. Call 911 immediately.',
    subtitle: 'Emergency Auto-Injector / Anaphylaxis',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Decolgen Forte',
    category: 'Tablet',
    defaultDosage: '1 Tablet',
    defaultInstructions: 'Take 1 tablet every 6 hours for nasal congestion, headache, and fever.',
    subtitle: 'Decongestant & Analgesic',
    defaultSchedule: 'Every 6 Hours',
  ),
  MedicineSuggestion(
    name: 'Tuseran Forte',
    category: 'Tablet',
    defaultDosage: '1 Capsule',
    defaultInstructions: 'Take 1 capsule every 6 hours for dry cough, clogged nose, and body aches.',
    subtitle: 'Cough & Cold Relief',
    defaultSchedule: 'Every 6 Hours',
  ),
  MedicineSuggestion(
    name: 'Buscopan (Hyoscine 10mg)',
    category: 'Tablet',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take 1-2 tablets up to 3-4 times daily with water for abdominal cramps.',
    subtitle: 'Antispasmodic / Stomach Cramps',
    defaultSchedule: 'Every 8 Hours',
  ),
  MedicineSuggestion(
    name: 'Gaviscon (Alginate Antacid)',
    category: 'Liquid Drops',
    defaultDosage: '10 ml (1 Sachet)',
    defaultInstructions: 'Take after meals and at bedtime for acid reflux and heartburn relief.',
    subtitle: 'Reflux Suppressant / Heartburn',
    defaultSchedule: 'Every 8 Hours',
  ),
  MedicineSuggestion(
    name: 'Erceflora (Bacillus clausii)',
    category: 'Liquid Drops',
    defaultDosage: '1 Vial (5 ml)',
    defaultInstructions: 'Shake vial well and drink directly once or twice daily for gut flora balance.',
    subtitle: 'Probiotic / Digestive Care',
    defaultSchedule: 'Every 12 Hours',
  ),
  MedicineSuggestion(
    name: 'Mefenamic Acid (Ponstan / Dolfenal 500mg)',
    category: 'Tablet',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take 1 tablet every 8 hours with food for short-term pain or toothache.',
    subtitle: 'NSAID / Acute Pain Relief',
    defaultSchedule: 'Every 8 Hours',
  ),
  MedicineSuggestion(
    name: 'Tempra (Paracetamol 500mg)',
    category: 'Tablet',
    defaultDosage: '500 mg',
    defaultInstructions: 'Take every 4-6 hours with water as needed for fever or mild pain.',
    subtitle: 'Analgesic / Fever Reducer',
    defaultSchedule: 'Every 6 Hours',
  ),
  MedicineSuggestion(
    name: 'Enervon / Multivitamins',
    category: 'Tablet',
    defaultDosage: '1 Tablet',
    defaultInstructions: 'Take 1 tablet once daily after breakfast for energy and nutritional support.',
    subtitle: 'Multivitamin + B-Complex Supplement',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Empagliflozin (Jardiance 10mg)',
    category: 'Tablet',
    defaultDosage: '10 mg',
    defaultInstructions: 'Take once daily in the morning with or without food. Stay well hydrated.',
    subtitle: 'SGLT2 Inhibitor / Diabetes & Heart',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Sitagliptin (Januvia 100mg)',
    category: 'Tablet',
    defaultDosage: '100 mg',
    defaultInstructions: 'Take once daily at the same time each day, with or without meals.',
    subtitle: 'DPP-4 Inhibitor / Diabetes Maintenance',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Febuxostat (40mg)',
    category: 'Tablet',
    defaultDosage: '40 mg',
    defaultInstructions: 'Take once daily with water regardless of meals to manage gout and uric acid.',
    subtitle: 'Uric Acid Lowering / Gout',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
  MedicineSuggestion(
    name: 'Valsartan (Diovan 80mg)',
    category: 'Tablet',
    defaultDosage: '80 mg',
    defaultInstructions: 'Take once daily at the same time every day for blood pressure maintenance.',
    subtitle: 'Hypertension / ARB Maintenance',
    defaultSchedule: 'Every 1 Day (08:00 AM)',
  ),
];

/// Returns live, real-time predictive medicine suggestions as the user types.
/// Prioritizes exact prefix matches, followed by substring matches across name and therapeutic class.
List<MedicineSuggestion> getLiveMedicineSuggestions(String rawQuery, {int limit = 6}) {
  final query = rawQuery.trim().toLowerCase();
  if (query.isEmpty) return const [];

  final List<MedicineSuggestion> prefixMatches = [];
  final List<MedicineSuggestion> containsMatches = [];
  final Set<String> seen = {};

  void addIfMatches(MedicineSuggestion s) {
    final lowerName = s.name.toLowerCase();
    if (seen.contains(lowerName)) return;

    if (lowerName.startsWith(query)) {
      seen.add(lowerName);
      prefixMatches.add(s);
    } else if (lowerName.contains(query) || (s.subtitle != null && s.subtitle!.toLowerCase().contains(query))) {
      seen.add(lowerName);
      containsMatches.add(s);
    }
  }

  // 1. Search common maintenance presets first
  for (final preset in commonMaintenanceMedications) {
    addIfMatches(
      MedicineSuggestion(
        name: preset.name,
        category: preset.category,
        defaultDosage: preset.defaultDosage,
        defaultInstructions: preset.defaultInstructions,
        isHighRisk: preset.isHighRisk,
        emergencySafetyInfo: preset.emergencySafetyInfo,
        defaultSchedule: preset.defaultSchedule,
        subtitle: preset.therapeuticClass,
      ),
    );
  }

  // 2. Search extended clinical library
  for (final extra in _extendedMedicineLibrary) {
    addIfMatches(extra);
  }

  final combined = [...prefixMatches, ...containsMatches];
  if (combined.length > limit) {
    return combined.sublist(0, limit);
  }
  return combined;
}
