/// Model representing a user's static, offline Emergency Profile.
/// Contains critical medical information for first responders,
/// along with an `updatedAt` Unix timestamp for offline-first synchronization.
class EmergencyProfile {
  static const int singletonId = 1;

  final int id;
  final String name;
  final String bloodType;
  final String allergies;
  final String emergencyContactName;
  final int updatedAt;

  const EmergencyProfile({
    this.id = singletonId,
    required this.name,
    required this.bloodType,
    required this.allergies,
    required this.emergencyContactName,
    required this.updatedAt,
  });

  EmergencyProfile copyWith({
    int? id,
    String? name,
    String? bloodType,
    String? allergies,
    String? emergencyContactName,
    int? updatedAt,
  }) {
    return EmergencyProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'bloodType': bloodType,
      'allergies': allergies,
      'emergencyContactName': emergencyContactName,
      'updatedAt': updatedAt,
    };
  }

  factory EmergencyProfile.fromMap(Map<String, dynamic> map) {
    return EmergencyProfile(
      id: (map['id'] as num?)?.toInt() ?? singletonId,
      name: map['name'] as String? ?? '',
      bloodType: map['bloodType'] as String? ?? '',
      allergies: map['allergies'] as String? ?? '',
      emergencyContactName: map['emergencyContactName'] as String? ?? '',
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  String toString() {
    return 'EmergencyProfile(id: $id, name: $name, bloodType: $bloodType, allergies: $allergies, emergencyContactName: $emergencyContactName, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EmergencyProfile &&
        other.id == id &&
        other.name == name &&
        other.bloodType == bloodType &&
        other.allergies == allergies &&
        other.emergencyContactName == emergencyContactName &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      bloodType,
      allergies,
      emergencyContactName,
      updatedAt,
    );
  }
}
