import 'dart:convert';

/// Represents a medication entry in the MedRemind application.
/// Built with offline-first support including synchronization flags
/// and timestamps for conflict resolution.
class Medication {
  final String id;
  final String name;
  final String dosage;
  final String scheduledTime;
  final String instructions;
  final String category; // e.g. "Morning", "Afternoon", "Evening", "Night"
  final bool isTaken;
  
  /// Epoch timestamp (in milliseconds) tracking when this record was last modified.
  /// Essential for offline-first local storage and sync conflict resolution.
  final int updatedAt;

  /// Flag indicating whether this record has been synced to the remote server/cloud.
  /// Used by local storage (e.g., SQLite / Hive) to query unsynced mutations.
  final bool isSynced;

  /// Optional custom high-risk warning message if applicable.
  final String? customWarning;

  /// Emergency safety and overdose warning information (e.g., maximum daily limits,
  /// clinical emergency protocols, and toxicity warnings).
  final String? emergencySafetyInfo;

  const Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.scheduledTime,
    required this.instructions,
    this.category = 'Daily',
    this.isTaken = false,
    required this.updatedAt,
    this.isSynced = false,
    this.customWarning,
    this.emergencySafetyInfo,
  });

  /// Known high-risk drug keywords (case-insensitive) that require prominent overdose warnings.
  /// Derived from WHO Model List of Essential Medicines & ISMP High-Alert Medication Guidelines.
  static const List<String> highRiskKeywords = [
    'painkiller',
    'painkillers',
    'cetirizine',
    'oxycodone',
    'hydrocodone',
    'tramadol',
    'morphine',
    'codeine',
    'fentanyl',
    'methadone',
    'warfarin',
    'coumadin',
    'digoxin',
    'insulin',
    'lithium',
    'aspirin 325',
    'paracetamol 1000',
    'acetaminophen 1000',
  ];

  /// Checks if the medication matches known high-risk drug criteria.
  bool get isHighRisk {
    if (emergencySafetyInfo != null && emergencySafetyInfo!.trim().isNotEmpty) {
      return true;
    }
    if (customWarning != null && customWarning!.trim().isNotEmpty) {
      return true;
    }
    final lowerName = name.toLowerCase();
    return highRiskKeywords.any((keyword) => lowerName.contains(keyword));
  }

  /// Returns a specific clinical safety warning message for high-risk medications.
  String get overdoseWarning {
    if (emergencySafetyInfo != null && emergencySafetyInfo!.trim().isNotEmpty) {
      return emergencySafetyInfo!;
    }
    if (customWarning != null && customWarning!.trim().isNotEmpty) {
      return customWarning!;
    }

    final lowerName = name.toLowerCase();
    if (lowerName.contains('cetirizine')) {
      return 'DO NOT EXCEED 1 TABLET (10mg) IN 24 HOURS. Overdose causes extreme drowsiness, tachycardia, urinary retention, and central nervous system depression.';
    } else if (lowerName.contains('painkiller') ||
        lowerName.contains('oxycodone') ||
        lowerName.contains('hydrocodone') ||
        lowerName.contains('codeine') ||
        lowerName.contains('tramadol') ||
        lowerName.contains('morphine') ||
        lowerName.contains('fentanyl') ||
        lowerName.contains('methadone')) {
      return 'STRICT OVERDOSE WARNING: High risk of severe respiratory depression, coma, addiction, and fatal overdose. Strictly adhere to schedule. Never take extra doses.';
    } else if (lowerName.contains('warfarin') || lowerName.contains('coumadin')) {
      return 'HIGH OVERDOSE BLEEDING RISK: Narrow therapeutic index. Overdose causes fatal internal hemorrhage. Strictly follow prescribed dosage and INR monitoring.';
    } else if (lowerName.contains('digoxin')) {
      return 'CRITICAL TOXICITY RISK: Narrow therapeutic window. Overdose causes lethal cardiac arrhythmias, nausea, vomiting, and visual halos.';
    } else if (lowerName.contains('insulin')) {
      return 'CRITICAL HYPOGLYCEMIA RISK: Overdose causes life-threatening hypoglycemia, loss of consciousness, and seizures. Measure blood glucose before administering.';
    }

    return 'OVERDOSE RISK: Strictly adhere to prescribed dosage. Consult doctor immediately or call Poison Control if double-dosed.';
  }

  /// Creates a copy of this Medication with modified fields.
  /// Automatically updates `updatedAt` to the current timestamp if not specified.
  Medication copyWith({
    String? id,
    String? name,
    String? dosage,
    String? scheduledTime,
    String? instructions,
    String? category,
    bool? isTaken,
    int? updatedAt,
    bool? isSynced,
    String? customWarning,
    String? emergencySafetyInfo,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      instructions: instructions ?? this.instructions,
      category: category ?? this.category,
      isTaken: isTaken ?? this.isTaken,
      updatedAt: updatedAt ?? DateTime.now().millisecondsSinceEpoch,
      isSynced: isSynced ?? this.isSynced,
      customWarning: customWarning ?? this.customWarning,
      emergencySafetyInfo: emergencySafetyInfo ?? this.emergencySafetyInfo,
    );
  }

  /// Converts this Medication instance into a Map suitable for SQLite, Hive, or JSON.
  Map<String, dynamic> toMap() {
    final warning = emergencySafetyInfo ?? customWarning;
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'scheduledTime': scheduledTime,
      'instructions': instructions,
      'category': category,
      'isTaken': isTaken ? 1 : 0, // SQLite compatibility
      'updatedAt': updatedAt,
      'isSynced': isSynced ? 1 : 0, // SQLite compatibility
      'customWarning': warning,
      'emergencySafetyInfo': warning,
    };
  }

  /// Creates a Medication instance from a Map (e.g. from SQLite or REST API response).
  factory Medication.fromMap(Map<String, dynamic> map) {
    final safetyInfo = (map['emergencySafetyInfo'] as String?) ??
        (map['customWarning'] as String?);
    return Medication(
      id: map['id'] as String,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      scheduledTime: map['scheduledTime'] as String,
      instructions: map['instructions'] as String,
      category: (map['category'] as String?) ?? 'Daily',
      isTaken: map['isTaken'] is int
          ? (map['isTaken'] as int) == 1
          : (map['isTaken'] as bool? ?? false),
      updatedAt: (map['updatedAt'] as num).toInt(),
      isSynced: map['isSynced'] is int
          ? (map['isSynced'] as int) == 1
          : (map['isSynced'] as bool? ?? false),
      customWarning: safetyInfo,
      emergencySafetyInfo: safetyInfo,
    );
  }

  /// Serializes to JSON string.
  String toJson() => json.encode(toMap());

  /// Deserializes from JSON string.
  factory Medication.fromJson(String source) =>
      Medication.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Medication(id: $id, name: $name, dosage: $dosage, isTaken: $isTaken, updatedAt: $updatedAt, isSynced: $isSynced, isHighRisk: $isHighRisk, emergencySafetyInfo: $emergencySafetyInfo)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Medication &&
        other.id == id &&
        other.name == name &&
        other.dosage == dosage &&
        other.scheduledTime == scheduledTime &&
        other.instructions == instructions &&
        other.category == category &&
        other.isTaken == isTaken &&
        other.updatedAt == updatedAt &&
        other.isSynced == isSynced &&
        (other.emergencySafetyInfo == emergencySafetyInfo ||
            other.customWarning == customWarning);
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      dosage,
      scheduledTime,
      instructions,
      category,
      isTaken,
      updatedAt,
      isSynced,
      emergencySafetyInfo ?? customWarning,
    );
  }
}

