import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/medication.dart';
import '../services/notification_service.dart';

/// SQLite Database Helper for MedRemind.
/// Implements full offline-first CRUD operations for [Medication] records,
/// strictly enforcing local mutation timestamps (`updatedAt`) and un-synced status flags (`isSynced = false`).
class DatabaseHelper {
  static String databaseName = 'medremind.db';
  static const int _databaseVersion = 1;
  static const String tableMedications = 'medications';

  // Column definitions
  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnDosage = 'dosage';
  static const String columnScheduledTime = 'scheduledTime';
  static const String columnInstructions = 'instructions';
  static const String columnCategory = 'category';
  static const String columnIsTaken = 'isTaken';
  static const String columnUpdatedAt = 'updatedAt';
  static const String columnIsSynced = 'isSynced';
  static const String columnCustomWarning = 'customWarning';

  // Singleton instance
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;

  static Database? _database;

  /// Returns the existing Database instance or initializes a new one.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initializes the SQLite database.
  /// Automatically wires `sqflite_common_ffi` if running on Windows, Linux, or macOS.
  Future<Database> _initDatabase() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (databaseName == inMemoryDatabasePath) {
      path = inMemoryDatabasePath;
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, databaseName);
    }

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// Closes and resets the singleton database instance (convenient for testing isolation).
  Future<void> resetForTesting({String? dbName}) async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    if (dbName != null) {
      databaseName = dbName;
    }
  }

  /// Initializes the medications table schema.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableMedications (
        $columnId TEXT PRIMARY KEY,
        $columnName TEXT NOT NULL,
        $columnDosage TEXT NOT NULL,
        $columnScheduledTime TEXT NOT NULL,
        $columnInstructions TEXT NOT NULL,
        $columnCategory TEXT NOT NULL,
        $columnIsTaken INTEGER NOT NULL DEFAULT 0,
        $columnUpdatedAt INTEGER NOT NULL,
        $columnIsSynced INTEGER NOT NULL DEFAULT 0,
        $columnCustomWarning TEXT
      )
    ''');
  }

  /// Inserts a new medication record into SQLite.
  /// 
  /// CRITICAL REQUIREMENT:
  /// Automatically sets `updatedAt` to the current Unix timestamp (milliseconds)
  /// and `isSynced` to `false` (0) so local mutations are tracked for future sync.
  Future<int> insertMedication(Medication medication) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Clone medication with enforced offline-first values
    final map = medication.toMap();
    map[columnUpdatedAt] = now;
    map[columnIsSynced] = 0; // false in SQLite integer representation

    final result = await db.insert(
      tableMedications,
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Call scheduleMedicationAlarm immediately after successful SQLite insertion
    try {
      final insertedMed = medication.copyWith(
        updatedAt: now,
        isSynced: false,
      );
      await NotificationService.instance.scheduleMedicationAlarm(insertedMed);
    } catch (e) {
      debugPrint('Notification scheduling skipped/failed: $e');
    }

    return result;
  }

  /// Updates an existing medication record in SQLite.
  /// 
  /// CRITICAL REQUIREMENT:
  /// Automatically sets `updatedAt` to the current Unix timestamp (milliseconds)
  /// and `isSynced` to `false` (0) to mark this record as modified and pending remote sync.
  Future<int> updateMedication(Medication medication) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;

    final map = medication.toMap();
    map[columnUpdatedAt] = now;
    map[columnIsSynced] = 0; // false in SQLite integer representation

    return await db.update(
      tableMedications,
      map,
      where: '$columnId = ?',
      whereArgs: [medication.id],
    );
  }

  /// Deletes a medication record by its unique ID.
  Future<int> deleteMedication(String id) async {
    final db = await database;
    final result = await db.delete(
      tableMedications,
      where: '$columnId = ?',
      whereArgs: [id],
    );

    // Cancel offline alarm when medication record is deleted
    try {
      await NotificationService.instance.cancelMedicationAlarm(id);
    } catch (_) {}

    return result;
  }

  /// Fetches all medication records from the SQLite database.
  Future<List<Medication>> getAllMedications() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableMedications,
      orderBy: '$columnScheduledTime ASC',
    );

    if (maps.isEmpty) {
      return [];
    }

    return maps.map((map) => Medication.fromMap(map)).toList();
  }

  /// Fetches a single medication by its ID.
  Future<Medication?> getMedicationById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableMedications,
      where: '$columnId = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return Medication.fromMap(maps.first);
    }
    return null;
  }

  /// Seeds initial medication data if the table is currently empty.
  /// Convenient for initial first launch or testing.
  Future<void> seedIfEmpty(List<Medication> initialList) async {
    final existing = await getAllMedications();
    if (existing.isEmpty) {
      for (final med in initialList) {
        await insertMedication(med);
      }
    }
  }

  /// Helper to mark records as synced when cloud synchronization finishes.
  Future<int> markAsSynced(String id) async {
    final db = await database;
    return await db.update(
      tableMedications,
      {columnIsSynced: 1},
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  /// Closes the database connection.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}

