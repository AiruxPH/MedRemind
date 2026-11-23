import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// NOTE: You can overwrite this file automatically by running:
///   `flutterfire configure`
/// Or paste your Firebase project keys below (or via the in-app Firebase Cloud Setup dialog).
class DefaultFirebaseOptions {
  static bool get isConfigured {
    try {
      final opts = currentPlatform;
      return opts.apiKey.isNotEmpty &&
          !opts.apiKey.startsWith('YOUR_') &&
          opts.projectId.isNotEmpty &&
          !opts.projectId.startsWith('YOUR_');
    } catch (_) {
      return false;
    }
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return web;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDBK64HskOIfz-yAQEca3vsJeFwuaxD07Y',
    appId: '1:974297083866:web:b058d348b88e8a18401ae3',
    messagingSenderId: '974297083866',
    projectId: 'medremind-e9832',
    authDomain: 'medremind-e9832.firebaseapp.com',
    storageBucket: 'medremind-e9832.firebasestorage.app',
    measurementId: 'G-5FZ4R55DX9',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCautz0VKO0ZBHWkCqDXmKE4OKv7bG_iew',
    appId: '1:974297083866:android:68f405011c503f7d401ae3',
    messagingSenderId: '974297083866',
    projectId: 'medremind-e9832',
    storageBucket: 'medremind-e9832.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB7yiAEHxMPJqRIt97O1BbeIbKQ2hDYycg',
    appId: '1:974297083866:ios:c766ec990bb83431401ae3',
    messagingSenderId: '974297083866',
    projectId: 'medremind-e9832',
    storageBucket: 'medremind-e9832.firebasestorage.app',
    iosClientId: '974297083866-3bpcors2j0184b5vgkku4f08ig76hnck.apps.googleusercontent.com',
    iosBundleId: 'com.example.medremind',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.firebasestorage.app',
    iosBundleId: 'com.example.medremind',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDBK64HskOIfz-yAQEca3vsJeFwuaxD07Y',
    appId: '1:974297083866:web:ad7c73f218fd43e7401ae3',
    messagingSenderId: '974297083866',
    projectId: 'medremind-e9832',
    authDomain: 'medremind-e9832.firebaseapp.com',
    storageBucket: 'medremind-e9832.firebasestorage.app',
    measurementId: 'G-F53LZKDKTW',
  );
}
