import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../firebase_options.dart';

/// Firebase initialization and configuration service
class FirebaseInitService {
  static bool _isInitialized = false;
  static bool _isConnected = false;
  static String? _error;

  static bool get isInitialized => _isInitialized;
  static bool get isConnected => _isConnected;
  static String? get error => _error;

  /// Initialize Firebase with proper error handling
  static Future<bool> initialize() async {
    try {
      if (_isInitialized) {
        return _isConnected;
      }

      // Initialize Firebase
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Only proceed with Firebase services if initialization was successful
      // Test Firestore connection first (it's more reliable for checking connectivity)
      await FirebaseFirestore.instance
          .collection('_test')
          .doc('connection')
          .get()
          .timeout(const Duration(seconds: 5));

      // If Firestore works, configure it for offline persistence
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      // Test Firebase Auth (this might fail with API key issues)
      try {
        final auth = FirebaseAuth.instance;
        await auth.signOut(); // Test if Firebase Auth is accessible
      } catch (authError) {
        print('⚠️ Firebase Auth not available: $authError');
        // Continue anyway - other services might work
      }

      // Configure Firebase Messaging
      try {
        final messaging = FirebaseMessaging.instance;
        await messaging.requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );
      } catch (messagingError) {
        print('⚠️ Firebase Messaging not available: $messagingError');
        // Continue anyway
      }

      _isInitialized = true;
      _isConnected = true;
      _error = null;

      print('✅ Firebase initialized and connected successfully');
      print('📱 Project: ${DefaultFirebaseOptions.currentPlatform.projectId}');

      return true;
    } catch (e) {
      _isInitialized = true;
      _isConnected = false;
      _error = e.toString();

      print('⚠️ Firebase initialization failed: $e');
      print('📱 Running in offline mode with mock data');

      return false;
    }
  }

  /// Get Firebase Auth instance with error handling
  static FirebaseAuth? getAuth() {
    if (!_isConnected) return null;
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      print('⚠️ Firebase Auth not available: $e');
      return null;
    }
  }

  /// Get Firestore instance with error handling
  static FirebaseFirestore? getFirestore() {
    if (!_isConnected) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      print('⚠️ Firestore not available: $e');
      return null;
    }
  }

  /// Get Firebase Messaging instance with error handling
  static FirebaseMessaging? getMessaging() {
    if (!_isConnected) return null;
    try {
      return FirebaseMessaging.instance;
    } catch (e) {
      print('⚠️ Firebase Messaging not available: $e');
      return null;
    }
  }

  /// Check if we're running in development mode
  static bool get isDevelopmentMode => !_isConnected;

  /// Get connection status for UI display
  static String get connectionStatus {
    if (!_isInitialized) return 'Initializing...';
    if (_isConnected) return 'Connected to Firebase';
    return 'Offline Mode (Mock Data)';
  }

  /// Get connection icon for UI display
  static String get connectionIcon {
    if (!_isInitialized) return '⏳';
    if (_isConnected) return '✅';
    return '📱';
  }

  /// Force reconnection attempt
  static Future<bool> reconnect() async {
    _isInitialized = false;
    _isConnected = false;
    _error = null;
    return await initialize();
  }
}

/// Provider for Firebase initialization status
final firebaseInitProvider = FutureProvider<bool>((ref) async {
  return await FirebaseInitService.initialize();
});

/// Provider for Firebase connection status
final firebaseConnectionProvider = Provider<Map<String, dynamic>>((ref) {
  return {
    'isInitialized': FirebaseInitService.isInitialized,
    'isConnected': FirebaseInitService.isConnected,
    'error': FirebaseInitService.error,
    'status': FirebaseInitService.connectionStatus,
    'icon': FirebaseInitService.connectionIcon,
    'isDevelopmentMode': FirebaseInitService.isDevelopmentMode,
  };
});

/// Provider for Firebase Auth instance
final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) {
  return FirebaseInitService.getAuth();
});

/// Provider for Firestore instance
final firestoreProvider = Provider<FirebaseFirestore?>((ref) {
  return FirebaseInitService.getFirestore();
});

/// Provider for Firebase Messaging instance
final firebaseMessagingProvider = Provider<FirebaseMessaging?>((ref) {
  return FirebaseInitService.getMessaging();
});
