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
    await DatabaseHelper.instance.resetForTesting(dbName: inMemoryDatabasePath);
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

  group('Welcome & Onboarding UI Tests', () {
    testWidgets('Renders onboarding screen explaining offline alarms & overdose safety',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MedRemindApp(showOnboarding: true));
      await tester.pumpAndSettle();

      // Check onboarding header
      expect(find.text('Welcome to MedRemind'), findsOneWidget);
      expect(find.text('Frictionless • Multi-Generational • Safe'), findsOneWidget);

      // Verify offline alarms explanation
      expect(find.text('100% OFFLINE RELIABILITY'), findsOneWidget);
      expect(find.text('Offline Alarms & Local Storage'), findsOneWidget);

      // Verify overdose safety explanation
      expect(find.text('CRITICAL OVERDOSE GUARD'), findsOneWidget);
      expect(find.text('High-Risk Overdose Protection'), findsOneWidget);

      // Verify Get Started CTA
      expect(find.text('GET STARTED'), findsOneWidget);

      // Tap Get Started and verify navigation into MainAppShell
      await tester.tap(find.text('GET STARTED'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Wait for SQLite database initialization and seeding on dashboard tab
      for (int i = 0; i < 15; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
          break;
        }
      }

      // Verify BottomNavigationBar with 3 tabs exists
      expect(find.text('Medications'), findsOneWidget);
      expect(find.text('Hydration'), findsOneWidget);
      expect(find.text('Emergency'), findsOneWidget);
    });
  });

  group('Main App Shell & Tab Navigation Tests', () {
    testWidgets('Navigates seamlessly between Medications, Hydration, and Emergency tabs',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Seed explicit test medications to verify rendering
      await tester.runAsync(() async {
        await DatabaseHelper.instance.insertMedication(
          Medication(
            id: 'test_painkiller',
            name: 'Painkillers (Acetaminophen)',
            dosage: '1 Capsule',
            scheduledTime: '12:00 PM',
            instructions: 'Take as needed',
            isTaken: false,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
        await DatabaseHelper.instance.insertMedication(
          Medication(
            id: 'test_cetirizine',
            name: 'Cetirizine 10mg',
            dosage: '1 Tablet',
            scheduledTime: '02:00 PM',
            instructions: 'Take daily',
            isTaken: true,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      });

      await tester.pumpWidget(const MedRemindApp(showOnboarding: false));

      // Wait for SQLite database initialization
      for (int i = 0; i < 15; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
          break;
        }
      }

      // Verify Tab 1 (Medications) is loaded by default
      expect(find.text('Offline Local Storage'), findsOneWidget);
      expect(find.text('TODAY’S PROGRESS'), findsOneWidget);
      expect(find.text('HIGH-RISK MEDICATION • OVERDOSE WARNING'), findsWidgets);
      expect(find.textContaining('Painkillers'), findsWidgets);
      expect(find.textContaining('Cetirizine'), findsWidgets);
      expect(find.text('TAKEN'), findsWidgets);
      expect(find.text('MARK TAKEN'), findsWidgets);

      // Switch to Tab 2: Hydration
      await tester.tap(find.text('Hydration'));
      await tester.pumpAndSettle();

      expect(find.text('Offline 8-Glass Daily Goal'), findsOneWidget);
      expect(find.text('of 8 glasses completed'), findsOneWidget);
      expect(find.text('+1 GLASS (250 ML)'), findsOneWidget);
      expect(find.text('Saved on this device • No internet needed'), findsOneWidget);

      // Tap +1 Glass in Hydration to increment massive counter
      await tester.tap(find.text('+1 GLASS (250 ML)'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      // Switch to Tab 3: Emergency
      await tester.tap(find.text('Emergency'));
      await tester.pumpAndSettle();

      expect(find.text('Medical ID Card'), findsOneWidget);
      expect(find.text('Offline First-Responder Profile'), findsOneWidget);

      // Verify empty state when no profile is created yet
      expect(find.text('No Emergency Profile Found'), findsOneWidget);
      expect(find.text('CREATE MEDICAL ID'), findsOneWidget);

      // Tap CREATE MEDICAL ID to open input form
      await tester.tap(find.text('CREATE MEDICAL ID'));
      await tester.pumpAndSettle();

      expect(find.text('Create Medical ID'), findsOneWidget);
      expect(find.text('SAVE MEDICAL ID'), findsOneWidget);

      // Fill in EmergencyProfile form
      await tester.enterText(find.byType(TextFormField).at(0), 'Eleanor M. Vance');
      await tester.enterText(find.byType(TextFormField).at(1), 'O+');
      await tester.enterText(find.byType(TextFormField).at(2), 'Penicillin, Sulfa');
      await tester.enterText(find.byType(TextFormField).at(3), 'Sarah Vance-Miller');

      // Save form
      await tester.tap(find.text('SAVE MEDICAL ID'));
      for (int i = 0; i < 15; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        if (find.text('MEDICAL ID CARD').evaluate().isNotEmpty) {
          break;
        }
      }
      await tester.pumpAndSettle();

      // Now Medical ID Card displays the saved static profile
      expect(find.text('MEDICAL ID CARD'), findsOneWidget);
      expect(find.text('PATIENT NAME'), findsOneWidget);
      expect(find.text('Eleanor M. Vance'), findsOneWidget);
      expect(find.text('BLOOD TYPE'), findsOneWidget);
      expect(find.text('O+'), findsOneWidget);
      expect(find.text('KNOWN ALLERGIES'), findsOneWidget);
      expect(find.text('Penicillin, Sulfa'), findsOneWidget);
      expect(find.text('EMERGENCY CONTACT'), findsOneWidget);
      expect(find.text('Sarah Vance-Miller'), findsOneWidget);

      // Verify STRICT REQUIREMENT: No active telephony or Call 911 buttons
      expect(find.text('CALL 911 NOW'), findsNothing);
      expect(find.text('CALL 911'), findsNothing);
      expect(find.text('CALL EMERGENCY CONTACT'), findsNothing);
      expect(find.text('CALL NOW'), findsNothing);

      // Verify editable feature via Top Corner Edit Icon
      expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      // Form is pre-filled with existing details
      expect(find.text('Edit Medical ID'), findsOneWidget);
      expect(find.text('Eleanor M. Vance'), findsOneWidget);
      expect(find.text('Sarah Vance-Miller'), findsOneWidget);

      // Modify the name
      await tester.enterText(find.byType(TextFormField).at(0), 'Eleanor Vance (Senior)');
      await tester.tap(find.text('SAVE MEDICAL ID'));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();

      for (int i = 0; i < 15; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        if (find.text('Eleanor Vance (Senior)').evaluate().isNotEmpty) {
          break;
        }
      }

      // Verify updated profile reflects on Medical ID Card
      expect(find.text('Eleanor Vance (Senior)'), findsOneWidget);
    });
  });
}
