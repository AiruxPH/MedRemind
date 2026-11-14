/// Record of a medication adherence action (Taken, Snoozed, or Skipped)
class AdherenceLog {
  final int? id;
  final String medicationId;
  final String medicationName;
  final String action; // 'taken', 'snoozed', 'skipped'
  final int timestamp; // Milliseconds since epoch
  final String scheduledTime;

  const AdherenceLog({
    this.id,
    required this.medicationId,
    required this.medicationName,
    required this.action,
    required this.timestamp,
    required this.scheduledTime,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'medicationId': medicationId,
      'medicationName': medicationName,
      'action': action,
      'timestamp': timestamp,
      'scheduledTime': scheduledTime,
    };
  }

  factory AdherenceLog.fromMap(Map<String, dynamic> map) {
    return AdherenceLog(
      id: map['id'] as int?,
      medicationId: map['medicationId'] as String,
      medicationName: map['medicationName'] as String,
      action: map['action'] as String,
      timestamp: map['timestamp'] as int,
      scheduledTime: (map['scheduledTime'] as String?) ?? '',
    );
  }
}
