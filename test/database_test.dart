import 'package:flutter_test/flutter_test.dart';
import 'package:medremind/database/database_helper.dart';
import 'package:medremind/models/medication.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper.instance.resetForTesting(dbName: inMemoryDatabasePath);
  });

  tearDown(() async {
    final db = await DatabaseHelper.instance.database;
    await db.delete(DatabaseHelper.tableMedications);
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  group('DatabaseHelper SQLite Integration Tests', () {
    test('insertMedication automatically sets updatedAt to Unix timestamp and isSynced to false', () async {
      final dbHelper = DatabaseHelper.instance;

      const initialTimestamp = 1000;
      final med = Medication(
        id: 'test_insert_1',
        name: 'Painkillers (Hydrocodone 5mg)',
        dosage: '1 Tablet every 6h',
        scheduledTime: '12:00 PM',
        instructions: 'Take with water',
        isTaken: false,
        updatedAt: initialTimestamp,
        isSynced: true, // Should be overridden to false on insert
      );

      final before = DateTime.now().millisecondsSinceEpoch;
      await dbHelper.insertMedication(med);
      final after = DateTime.now().millisecondsSinceEpoch;

      final fetched = await dbHelper.getMedicationById('test_insert_1');
      expect(fetched, isNotNull);
      expect(fetched!.name, 'Painkillers (Hydrocodone 5mg)');
      expect(fetched.isSynced, isFalse); // Crucial requirement
      expect(fetched.updatedAt, greaterThanOrEqualTo(before)); // Crucial requirement
      expect(fetched.updatedAt, lessThanOrEqualTo(after));
      expect(fetched.isHighRisk, isTrue);
    });

    test('updateMedication automatically updates updatedAt to Unix timestamp and sets isSynced to false', () async {
      final dbHelper = DatabaseHelper.instance;

      final med = Medication(
        id: 'test_update_1',
        name: 'Cetirizine 10mg',
        dosage: '1 Tablet',
        scheduledTime: '02:00 PM',
        instructions: 'Take daily',
        isTaken: false,
        updatedAt: 5000,
        isSynced: true,
      );

      await dbHelper.insertMedication(med);

      // Now simulate a cloud sync
      await dbHelper.markAsSynced('test_update_1');
      var fetched = await dbHelper.getMedicationById('test_update_1');
      expect(fetched!.isSynced, isTrue);

      await Future.delayed(const Duration(milliseconds: 10));

      final beforeUpdate = DateTime.now().millisecondsSinceEpoch;
      // Senior marks medication as taken
      final updated = fetched.copyWith(isTaken: true);
      await dbHelper.updateMedication(updated);
      final afterUpdate = DateTime.now().millisecondsSinceEpoch;

      fetched = await dbHelper.getMedicationById('test_update_1');
      expect(fetched, isNotNull);
      expect(fetched!.isTaken, isTrue);
      expect(fetched.isSynced, isFalse); // Crucial requirement: must be reset to false on update!
      expect(fetched.updatedAt, greaterThanOrEqualTo(beforeUpdate)); // Crucial requirement
      expect(fetched.updatedAt, lessThanOrEqualTo(afterUpdate));
    });

    test('getAllMedications and deleteMedication work correctly', () async {
      final dbHelper = DatabaseHelper.instance;

      final med1 = Medication(
        id: 'm1',
        name: 'Lisinopril 10mg',
        dosage: '1 Tab',
        scheduledTime: '08:00 AM',
        instructions: 'Morning',
        updatedAt: 1,
      );
      final med2 = Medication(
        id: 'm2',
        name: 'Metformin 500mg',
        dosage: '1 Tab',
        scheduledTime: '09:00 AM',
        instructions: 'Breakfast',
        updatedAt: 1,
      );

      await dbHelper.insertMedication(med1);
      await dbHelper.insertMedication(med2);

      final all = await dbHelper.getAllMedications();
      expect(all.length, 2);

      // Delete one
      await dbHelper.deleteMedication('m1');
      final remaining = await dbHelper.getAllMedications();
      expect(remaining.length, 1);
      expect(remaining.first.id, 'm2');
    });
  });
}
