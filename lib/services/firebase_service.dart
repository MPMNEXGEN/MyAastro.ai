import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase initialization service.
///
/// On mobile (Android/iOS), Firebase is configured via `google-services.json`
/// and `GoogleService-Info.plist`. On web, it's configured via
/// `web/firebase-config.js` or environment variables.
///
/// If Firebase is not configured, the app runs in demo mode and all Firebase
/// features (Auth, Firestore, Crashlytics, Messaging) are silently disabled.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  static bool _initialized = false;
  static String? _initError;

  /// Initializes Firebase. Never throws — failures are caught and the app
  /// continues in demo mode.
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      if (kIsWeb) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
            authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
            projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
            storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
            messagingSenderId: String.fromEnvironment(
              'FIREBASE_MESSAGING_SENDER_ID',
            ),
            appId: String.fromEnvironment('FIREBASE_APP_ID'),
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
      _initialized = true;
      _initError = null;
    } catch (e) {
      _initialized = false;
      _initError = e.toString();
      // Firebase not configured yet — app still runs in offline/demo mode.
      debugPrint('Firebase not configured (demo mode): $e');
    }
  }

  /// Whether Firebase has been successfully initialized.
  bool get isInitialized => _initialized;

  /// The error message from the last initialization attempt, if any.
  String? get initError => _initError;

  /// Whether the app is running in demo mode (Firebase not configured).
  bool get isDemoMode => !_initialized;
}
