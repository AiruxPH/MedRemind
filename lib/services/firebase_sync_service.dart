import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../database/database_helper.dart';
import '../firebase_options.dart';
import '../models/emergency_profile.dart';
import '../models/medication.dart';

class SyncResult {
  final bool success;
  final String message;
  final int pushedCount;
  final int pulledCount;

  const SyncResult({
    required this.success,
    required this.message,
    this.pushedCount = 0,
    this.pulledCount = 0,
  });
}

/// Online Cloud Synchronization & Google Authentication Service using Firebase.
/// Bridges the local SQLite database ([DatabaseHelper]) with Cloud Firestore
/// while preserving offline-first responsiveness.
class FirebaseSyncService extends ChangeNotifier {
  FirebaseSyncService._internal();
  static final FirebaseSyncService instance = FirebaseSyncService._internal();
  factory FirebaseSyncService() => instance;

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  bool _isInitialized = false;
  bool _isSyncing = false;
  User? _currentUser;
  DateTime? _lastSyncedAt;
  String? _lastError;

  bool get isInitialized => _isInitialized;
  bool get isSyncing => _isSyncing;
  User? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get lastError => _lastError;

  /// Initializes Firebase Core and listens to Google authentication state changes.
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      if (Firebase.apps.isEmpty) {
        // 1. Check if user saved custom Firebase configuration keys in local SQLite
        final savedApiKey = await _dbHelper.getAppSetting('firebase_api_key');
        final savedAppId = await _dbHelper.getAppSetting('firebase_app_id');
        final savedProjectId = await _dbHelper.getAppSetting('firebase_project_id');
        final savedSenderId = await _dbHelper.getAppSetting('firebase_sender_id');

        if (savedApiKey != null &&
            savedApiKey.isNotEmpty &&
            savedAppId != null &&
            savedAppId.isNotEmpty &&
            savedProjectId != null &&
            savedProjectId.isNotEmpty) {
          await Firebase.initializeApp(
            options: FirebaseOptions(
              apiKey: savedApiKey,
              appId: savedAppId,
              messagingSenderId: savedSenderId ?? '',
              projectId: savedProjectId,
              authDomain: '$savedProjectId.firebaseapp.com',
              storageBucket: '$savedProjectId.firebasestorage.app',
            ),
          );
        } else if (DefaultFirebaseOptions.isConfigured) {
          // 2. Use firebase_options.dart if configured via flutterfire configure
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        } else {
          // 3. Fallback to native platform config (e.g. google-services.json on Android)
          await Firebase.initializeApp();
        }
      }

      _isInitialized = true;
      _lastError = null;

      // Subscribe to FirebaseAuth user state
      _currentUser = FirebaseAuth.instance.currentUser;
      FirebaseAuth.instance.authStateChanges().listen((User? user) {
        _currentUser = user;
        notifyListeners();
      });

      notifyListeners();
      return true;
    } catch (e) {
      _isInitialized = false;
      _lastError = e.toString();
      debugPrint('Firebase initialization notice: $e');
      notifyListeners();
      return false;
    }
  }

  /// Saves Firebase project configuration keys locally in SQLite and initializes Firebase immediately.
  Future<bool> saveAndInitializeConfig({
    required String apiKey,
    required String appId,
    required String projectId,
    required String messagingSenderId,
  }) async {
    await _dbHelper.setAppSetting('firebase_api_key', apiKey.trim());
    await _dbHelper.setAppSetting('firebase_app_id', appId.trim());
    await _dbHelper.setAppSetting('firebase_project_id', projectId.trim());
    await _dbHelper.setAppSetting('firebase_sender_id', messagingSenderId.trim());

    _isInitialized = false;
    return await initialize();
  }

  /// Signs in the user with their Google Account and triggers an immediate two-way cloud sync.
  Future<User?> signInWithGoogle() async {
    final ready = await initialize();
    if (!ready) {
      throw Exception(
        'Firebase is not configured yet. Please add your Firebase project keys or google-services.json.',
      );
    }

    try {
      UserCredential userCredential;

      if (kIsWeb ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      } else {
        final GoogleSignIn googleSignIn = GoogleSignIn(scopes: ['email']);
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          return null; // User canceled the sign-in flow
        }

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      }

      _currentUser = userCredential.user;
      _lastError = null;
      notifyListeners();

      if (_currentUser != null) {
        await syncAll();
      }

      return _currentUser;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Signs out from Google and Firebase Auth. Local SQLite data remains intact for offline use.
  Future<void> signOut() async {
    try {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        final GoogleSignIn googleSignIn = GoogleSignIn();
        await googleSignIn.signOut();
      }
    } catch (_) {}

    if (_isInitialized) {
      await FirebaseAuth.instance.signOut();
    }
    _currentUser = null;
    notifyListeners();
  }

  /// Performs a full two-way synchronization between local SQLite and Cloud Firestore.
  /// Uses Last-Write-Wins (`updatedAt` Unix epoch milliseconds) for conflict resolution.
  Future<SyncResult> syncAll() async {
    final ready = await initialize();
    if (!ready) {
      return const SyncResult(
        success: false,
        message: 'Firebase is not configured yet.',
      );
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const SyncResult(
        success: false,
        message: 'Please sign in with your Google Account to sync online.',
      );
    }

    if (_isSyncing) {
      return const SyncResult(
        success: false,
        message: 'Sync is already in progress.',
      );
    }

    _isSyncing = true;
    _lastError = null;
    notifyListeners();

    int pushed = 0;
    int pulled = 0;

    try {
      final firestore = FirebaseFirestore.instance;
      final userDocRef = firestore.collection('users').doc(user.uid);

      // 1. Update user profile document metadata
      await userDocRef.set({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'lastSyncedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // 2. Two-Way Medications Sync (users/{uid}/medications/{medId})
      final medsCol = userDocRef.collection('medications');
      final localMeds = await _dbHelper.getAllMedications();
      final remoteSnapshot = await medsCol.get();

      final Map<String, Medication> localMap = {
        for (final m in localMeds) m.id: m,
      };
      final Map<String, Map<String, dynamic>> remoteMap = {
        for (final doc in remoteSnapshot.docs) doc.id: doc.data(),
      };

      // 2a. Push local medications that are unsynced, missing remotely, or newer than remote
      for (final localMed in localMeds) {
        final remoteData = remoteMap[localMed.id];
        final int remoteUpdatedAt = (remoteData?['updatedAt'] as num?)?.toInt() ?? 0;
        final bool isDeletedRemotely = remoteData?['isDeleted'] == true;

        if (isDeletedRemotely && remoteUpdatedAt > localMed.updatedAt) {
          await _dbHelper.deleteMedication(localMed.id);
          pulled++;
          continue;
        }

        if (remoteData == null || !localMed.isSynced || localMed.updatedAt >= remoteUpdatedAt) {
          final payload = localMed.toMap();
          payload['isSynced'] = true;
          payload['isDeleted'] = false;
          await medsCol.doc(localMed.id).set(payload, SetOptions(merge: true));
          await _dbHelper.markAsSynced(localMed.id);
          pushed++;
        }
      }

      // 2b. Pull remote medications that do not exist locally or are newer than local
      for (final entry in remoteMap.entries) {
        final medId = entry.key;
        final data = entry.value;
        if (data['isDeleted'] == true) continue;

        final int remoteUpdatedAt = (data['updatedAt'] as num?)?.toInt() ?? 0;
        final localMed = localMap[medId];

        if (localMed == null || remoteUpdatedAt > localMed.updatedAt) {
          final remoteMed = Medication.fromMap({
            ...data,
            'id': medId,
            'isSynced': 1,
          });
          await _dbHelper.upsertSyncedMedication(remoteMed);
          pulled++;
        }
      }

      // 3. Two-Way Daily Hydration Sync (users/{uid}/hydration_logs/{YYYY-MM-DD})
      final now = DateTime.now();
      final todayKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final hydrationDocRef = userDocRef.collection('hydration_logs').doc(todayKey);
      final localGlasses = await _dbHelper.getHydrationGlasses(date: todayKey);
      final remoteHydrationSnap = await hydrationDocRef.get();

      if (remoteHydrationSnap.exists) {
        final remoteGlasses =
            (remoteHydrationSnap.data()?['glassesDrunk'] as num?)?.toInt() ?? 0;
        if (remoteGlasses > localGlasses) {
          await _dbHelper.setHydrationGlasses(remoteGlasses, date: todayKey);
        } else if (localGlasses > remoteGlasses) {
          await hydrationDocRef.set({
            'date': todayKey,
            'glassesDrunk': localGlasses,
            'updatedAt': DateTime.now().millisecondsSinceEpoch,
          }, SetOptions(merge: true));
        }
      } else if (localGlasses > 0) {
        await hydrationDocRef.set({
          'date': todayKey,
          'glassesDrunk': localGlasses,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });
      }

      // 4. Two-Way Emergency Profile Sync (users/{uid}/emergency_profile/main)
      final profileDocRef = userDocRef.collection('emergency_profile').doc('main');
      final localProfile = await _dbHelper.getEmergencyProfile();
      final remoteProfileSnap = await profileDocRef.get();

      if (localProfile != null && remoteProfileSnap.exists) {
        final rData = remoteProfileSnap.data()!;
        final rUpdated = (rData['updatedAt'] as num?)?.toInt() ?? 0;
        if (localProfile.updatedAt >= rUpdated) {
          await profileDocRef.set(localProfile.toMap(), SetOptions(merge: true));
        } else {
          await _dbHelper.saveEmergencyProfile(EmergencyProfile.fromMap(rData));
        }
      } else if (localProfile != null && !remoteProfileSnap.exists) {
        await profileDocRef.set(localProfile.toMap());
      } else if (localProfile == null && remoteProfileSnap.exists) {
        await _dbHelper.saveEmergencyProfile(
          EmergencyProfile.fromMap(remoteProfileSnap.data()!),
        );
      }

      // 5. Push recent Adherence Logs (users/{uid}/adherence_logs/{timestamp}_{medId})
      final logs = await _dbHelper.getAllAdherenceLogs(limit: 25);
      final logsCol = userDocRef.collection('adherence_logs');
      for (final log in logs) {
        final docId = '${log.timestamp}_${log.medicationId}';
        await logsCol.doc(docId).set(log.toMap(), SetOptions(merge: true));
      }

      _lastSyncedAt = DateTime.now();
      _isSyncing = false;
      notifyListeners();

      return SyncResult(
        success: true,
        message: '✔ Synced with Google Cloud ($pushed uploaded, $pulled downloaded)!',
        pushedCount: pushed,
        pulledCount: pulled,
      );
    } catch (e) {
      _isSyncing = false;
      _lastError = e.toString();
      notifyListeners();
      return SyncResult(
        success: false,
        message: 'Sync failed: $e',
      );
    }
  }

  /// Marks a medication as soft-deleted in Cloud Firestore when deleted locally.
  Future<void> deleteRemoteMedication(String medicationId) async {
    if (!_isInitialized || _currentUser == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('medications')
          .doc(medicationId)
          .set({
        'isDeleted': true,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Remote delete notice: $e');
    }
  }
}
