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
  });

  /// Known high-risk drug keywords (case-insensitive) that require prominent overdose warnings.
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
  ];

  /// Checks if the medication matches known high-risk drug criteria.
  bool get isHighRisk {
    final lowerName = name.toLowerCase();
    return highRiskKeywords.any((keyword) => lowerName.contains(keyword));
  }

  /// Returns a specific clinical safety warning message for high-risk medications.
  String get overdoseWarning {
    if (customWarning != null && customWarning!.isNotEmpty) {
      return customWarning!;
    }

    final lowerName = name.toLowerCase();
    if (lowerName.contains('cetirizine')) {
      return 'DO NOT EXCEED 1 TABLET IN 24 HOURS. Overdose causes extreme drowsiness, tachycardia, and urinary retention.';
    } else if (lowerName.contains('painkiller') ||
        lowerName.contains('oxycodone') ||
        lowerName.contains('hydrocodone') ||
        lowerName.contains('codeine') ||
        lowerName.contains('tramadol') ||
        lowerName.contains('morphine')) {
      return 'STRICT OVERDOSE WARNING: High risk of severe respiratory depression, addiction, and fatal overdose. Strictly adhere to schedule. Do not take extra doses.';
    }

    return 'OVERDOSE RISK: Strictly adhere to prescribed dosage. Consult doctor immediately if double-dosed.';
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
    );
  }

  /// Converts this Medication instance into a Map suitable for SQLite, Hive, or JSON.
  Map<String, dynamic> toMap() {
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
      'customWarning': customWarning,
    };
  }

  /// Creates a Medication instance from a Map (e.g. from SQLite or REST API response).
  factory Medication.fromMap(Map<String, dynamic> map) {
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
      customWarning: map['customWarning'] as String?,
    );
  }

  /// Serializes to JSON string.
  String toJson() => json.encode(toMap());

  /// Deserializes from JSON string.
  factory Medication.fromJson(String source) =>
      Medication.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Medication(id: $id, name: $name, dosage: $dosage, isTaken: $isTaken, updatedAt: $updatedAt, isSynced: $isSynced, isHighRisk: $isHighRisk)';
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
        other.customWarning == customWarning;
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
      customWarning,
    );
  }
}

