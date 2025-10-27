import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business_models.dart';

class FirebaseAuthService {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user stream
  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  firebase_auth.User? get currentUser => _auth.currentUser;

  // Sign in with email and password
  Future<firebase_auth.UserCredential?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final firebase_auth.UserCredential result = await _auth
          .signInWithEmailAndPassword(email: email, password: password);
      return result;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Create user account
  Future<firebase_auth.UserCredential?> createUserWithEmailAndPassword(
    String email,
    String password,
    AppUser userData,
  ) async {
    try {
      final firebase_auth.UserCredential result = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Store user data in Firestore
      if (result.user != null) {
        await _createUserDocument(result.user!.uid, userData);
      }

      return result;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Get user data from Firestore
  Future<AppUser?> getUserData(String uid) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return AppUser(
          id: data['id'],
          name: data['name'],
          email: data['email'],
          role: UserRole.values.firstWhere((e) => e.toString() == data['role']),
          shopId: data['shopId'],
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  // Create user document in Firestore
  Future<void> _createUserDocument(String uid, AppUser userData) async {
    await _firestore.collection('users').doc(uid).set({
      'id': userData.id,
      'name': userData.name,
      'email': userData.email,
      'role': userData.role.toString(),
      'shopId': userData.shopId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed login attempts. Please try again later.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }

  // Initialize default users (for migration from mock data)
  Future<void> initializeDefaultUsers() async {
    final List<Map<String, dynamic>> defaultUsers = [
      {
        'email': 'admin@flyingmarket.com',
        'password': 'admin123',
        'userData': AppUser(
          id: 'admin',
          name: 'System Administrator',
          email: 'admin@flyingmarket.com',
          role: UserRole.admin,
          shopId: null,
        ),
      },
      {
        'email': 'tarangire@flyingmarket.com',
        'password': 'worker123',
        'userData': AppUser(
          id: 'tarangire',
          name: 'Tarangire Shop Manager',
          email: 'tarangire@flyingmarket.com',
          role: UserRole.worker,
          shopId: 'tarangire',
        ),
      },
      {
        'email': 'serengeti@flyingmarket.com',
        'password': 'worker123',
        'userData': AppUser(
          id: 'serengeti',
          name: 'Serengeti Shop Manager',
          email: 'serengeti@flyingmarket.com',
          role: UserRole.worker,
          shopId: 'serengeti',
        ),
      },
      {
        'email': 'ngorongoro@flyingmarket.com',
        'password': 'worker123',
        'userData': AppUser(
          id: 'ngorongoro',
          name: 'Ngorongoro Shop Manager',
          email: 'ngorongoro@flyingmarket.com',
          role: UserRole.worker,
          shopId: 'ngorongoro',
        ),
      },
      {
        'email': 'manyara@flyingmarket.com',
        'password': 'worker123',
        'userData': AppUser(
          id: 'manyara',
          name: 'Manyara Shop Manager',
          email: 'manyara@flyingmarket.com',
          role: UserRole.worker,
          shopId: 'manyara',
        ),
      },
      {
        'email': 'kilimanjaro@flyingmarket.com',
        'password': 'worker123',
        'userData': AppUser(
          id: 'kilimanjaro',
          name: 'Kilimanjaro Shop Manager',
          email: 'kilimanjaro@flyingmarket.com',
          role: UserRole.worker,
          shopId: 'kilimanjaro',
        ),
      },
      {
        'email': 'congo@flyingmarket.com',
        'password': 'worker123',
        'userData': AppUser(
          id: 'congo',
          name: 'Congo Shop Manager',
          email: 'congo@flyingmarket.com',
          role: UserRole.worker,
          shopId: 'congo',
        ),
      },
    ];

    for (final user in defaultUsers) {
      try {
        // Check if user already exists
        final existingUser = await getUserByEmail(user['email']);
        if (existingUser == null) {
          await createUserWithEmailAndPassword(
            user['email'],
            user['password'],
            user['userData'],
          );
          print('Created user: ${user['email']}');
        }
      } catch (e) {
        print('Failed to create user ${user['email']}: $e');
      }
    }
  }

  // Get user by email (for checking existence)
  Future<firebase_auth.User?> getUserByEmail(String email) async {
    try {
      final methods = await _auth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty ? _auth.currentUser : null;
    } catch (e) {
      return null;
    }
  }
}

// Providers
final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService();
});

final authStateProvider = StreamProvider<firebase_auth.User?>((ref) {
  final authService = ref.watch(firebaseAuthServiceProvider);
  return authService.authStateChanges;
});

final currentFirebaseUserProvider = FutureProvider<AppUser?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final authService = ref.watch(firebaseAuthServiceProvider);

  return authState.when(
    data: (user) async {
      if (user != null) {
        return await authService.getUserData(user.uid);
      }
      return null;
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
