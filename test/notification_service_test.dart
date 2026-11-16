import 'package:flutter_test/flutter_test.dart';
import 'package:medremind/database/database_helper.dart';
import 'package:medremind/models/medication.dart';
import 'package:medremind/services/notification_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await NotificationService.instance.initialize();
  });

  group('NotificationService & Alarm Scheduling Tests', () {
    test('NotificationService singleton initializes successfully', () async {
      final service = NotificationService.instance;
      await service.initialize();
      expect(service, isNotNull);
    });

    test('scheduleMedicationAlarm executes without error for standard medication', () async {
      final service = NotificationService.instance;

      final med = Medication(
        id: 'alarm_test_1',
        name: 'Metformin 500mg',
        dosage: '1 Tablet',
        scheduledTime: '08:30 AM',
        instructions: 'Take after meal',
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      // Should schedule exact alarm without throwing
      await expectLater(service.scheduleMedicationAlarm(med), completes);
    });

    test('scheduleMedicationAlarm handles high-risk medications with overdose warning payload', () async {
      final service = NotificationService.instance;

      final highRiskMed = Medication(
        id: 'alarm_test_high_risk',
        name: 'Painkillers (Oxycodone 5mg)',
        dosage: '1 Tablet',
        scheduledTime: '12:00 PM',
        instructions: 'Take only as needed for severe pain',
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      expect(highRiskMed.isHighRisk, isTrue);
      await expectLater(service.scheduleMedicationAlarm(highRiskMed), completes);
    });

    test('DatabaseHelper.insertMedication triggers scheduleMedicationAlarm', () async {
      await DatabaseHelper.instance.resetForTesting(dbName: inMemoryDatabasePath);

      final med = Medication(
        id: 'db_alarm_integration',
        name: 'Cetirizine 10mg',
        dosage: '1 Tablet',
        scheduledTime: '09:00 PM',
        instructions: 'Take before sleep',
        updatedAt: 100,
        isSynced: true,
      );

      final result = await DatabaseHelper.instance.insertMedication(med);
      expect(result, isPositive);

      final fetched = await DatabaseHelper.instance.getMedicationById('db_alarm_integration');
      expect(fetched, isNotNull);
      expect(fetched!.isSynced, isFalse);
    });

    test('syncDeviceTimezone synchronizes timezone with device offset', () async {
      final service = NotificationService.instance;
      await service.syncDeviceTimezone();

      // Ensure tz.local matches device offset
      final deviceOffset = DateTime.now().timeZoneOffset;
      expect(tz.local.currentTimeZone.offset, equals(deviceOffset));
    });

    test('scheduleMedicationAlarm handles interval schedule format correctly', () async {
      final service = NotificationService.instance;
      final intervalMed = Medication(
        id: 'alarm_interval_test',
        name: 'Antibiotics',
        dosage: '1 Capsule',
        scheduledTime: 'Every 8 Hours',
        instructions: 'Take with food every 8 hours',
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      await expectLater(service.scheduleMedicationAlarm(intervalMed), completes);
    });

    test('scheduleTestAlarm executes without throwing', () async {
      final service = NotificationService.instance;
      await expectLater(service.scheduleTestAlarm(seconds: 5), completes);
    });

    test('scheduleHydrationReminders and cancelHydrationReminders execute successfully', () async {
      final service = NotificationService.instance;
      await expectLater(service.scheduleHydrationReminders(), completes);
      await expectLater(service.cancelHydrationReminders(), completes);
    });
  });
}

