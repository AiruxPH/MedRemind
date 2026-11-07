import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medremind/database/database_helper.dart';
import 'package:medremind/main.dart';
import 'package:medremind/models/medication.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper.instance.resetForTesting(dbName: 'test_widget.db');
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  group('Medication Model & Safety Tests', () {
    test('Medication model initializes correctly with updatedAt and isSynced', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      final med = Medication(
        id: 'test_1',
        name: 'Normal Med 10mg',
        dosage: '1 Tablet',
        scheduledTime: '08:00 AM',
        instructions: 'Take with food',
        updatedAt: now,
        isSynced: true,
      );

      expect(med.id, 'test_1');
      expect(med.updatedAt, now);
      expect(med.isSynced, isTrue);
      expect(med.isHighRisk, isFalse);
    });

    test('Medication model flags high-risk drugs for Painkillers and Cetirizine', () {
      final painkiller = Medication(
        id: 'pk_1',
        name: 'Painkillers (Acetaminophen / Codeine)',
        dosage: '1 Capsule',
        scheduledTime: '12:00 PM',
        instructions: 'Take as needed',
        updatedAt: 12345678,
        isSynced: false,
      );

      final allergy = Medication(
        id: 'al_1',
        name: 'Cetirizine 10mg',
        dosage: '1 Tablet',
        scheduledTime: '02:00 PM',
        instructions: 'Take daily',
        updatedAt: 12345678,
        isSynced: true,
      );

      expect(painkiller.isHighRisk, isTrue);
      expect(painkiller.overdoseWarning, contains('OVERDOSE WARNING'));

      expect(allergy.isHighRisk, isTrue);
      expect(allergy.overdoseWarning, contains('DO NOT EXCEED 1 TABLET'));
    });

    test('Medication model serialization and deserialization works seamlessly', () {
      final med = Medication(
        id: 'test_map',
        name: 'Painkillers',
        dosage: '1 Tab',
        scheduledTime: '10:00 AM',
        instructions: 'Use caution',
        isTaken: true,
        updatedAt: 1700000000,
        isSynced: false,
      );

      final map = med.toMap();
      expect(map['isTaken'], 1);
      expect(map['isSynced'], 0);
      expect(map['updatedAt'], 1700000000);

      final restored = Medication.fromMap(map);
      expect(restored.id, med.id);
      expect(restored.isTaken, isTrue);
      expect(restored.isSynced, isFalse);
      expect(restored.updatedAt, 1700000000);
      expect(restored.isHighRisk, isTrue);
    });
  });

  group('Medication Dashboard UI Tests', () {
    testWidgets('Renders dashboard header, checklist, and high-risk overdose warnings',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MedRemindApp());

      // Wait for SQLite database initialization and seeding to complete
      for (int i = 0; i < 15; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
          break;
        }
      }

      // Check title and progress
      expect(find.text('MedRemind'), findsOneWidget);
      expect(find.text('SQLite Offline-First Storage'), findsOneWidget);
      expect(find.text('TODAY’S PROGRESS'), findsOneWidget);

      // Verify the high-risk reminder banner at top
      expect(find.textContaining('SAFETY REMINDER'), findsOneWidget);

      // Verify prominent overdose warning for high-risk drugs
      expect(find.text('HIGH-RISK MEDICATION • OVERDOSE WARNING'), findsWidgets);
      expect(find.textContaining('Painkillers'), findsWidgets);
      expect(find.textContaining('Cetirizine'), findsWidgets);

      // Verify large checklist buttons exist
      expect(find.text('MEDICATION TAKEN'), findsWidgets);
      expect(find.text('MARK AS TAKEN'), findsWidgets);
    });
  });
}
