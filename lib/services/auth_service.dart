import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/chat_user.dart';
import 'firestore_service.dart';

/// Authentication service to handle user authentication with Firebase
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirestoreService _firestoreService = FirestoreService();

  /// Get current user
  static User? get currentUser => _auth.currentUser;

  /// Get current user ID
  static String? get currentUserId => _auth.currentUser?.uid;

  /// Stream of authentication state changes
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  static Future<ChatUser?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Clean and validate email
      final cleanEmail = email.trim().toLowerCase();

      if (kDebugMode) {
        print('Attempting to sign in with email: $cleanEmail');
      }

      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      if (result.user != null) {
        if (kDebugMode) {
          print('Sign in successful for user: ${result.user!.uid}');
        }

        // Check if user document exists in Firestore, create if not
        final existingUser = await _firestoreService.getUser(result.user!.uid);
        if (existingUser == null) {
          // Create user document for existing Firebase Auth user
          final newUser = ChatUser(
            uid: result.user!.uid,
            email: result.user!.email ?? cleanEmail,
            name: result.user!.displayName ?? 'User',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isOnline: true,
          );
          await _firestoreService.createUser(newUser);
          return newUser;
        }

        // Update user's online status
        await _firestoreService.updateUserOnlineStatus(
          result.user!.uid,
          isOnline: true,
        );

        // Get user data from Firestore
        return existingUser;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print('Firebase Auth Error - Code: ${e.code}, Message: ${e.message}');
      }
      throw _handleAuthException(e);
    } catch (e) {
      if (kDebugMode) {
        print('Unknown sign in error: $e');
      }
      throw 'An unknown error occurred during sign in';
    }
  }

  /// Register with email and password
  static Future<ChatUser?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (result.user != null) {
        // Create user document in Firestore
        final chatUser = ChatUser(
          uid: result.user!.uid,
          email: email.trim(),
          name: name.trim(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isOnline: true,
        );

        await _firestoreService.createUser(chatUser);
        return chatUser;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print('Registration error: ${e.message}');
      }
      throw _handleAuthException(e);
    } catch (e) {
      if (kDebugMode) {
        print('Unknown registration error: $e');
      }
      throw 'An unknown error occurred during registration';
    }
  }

  /// Sign out
  static Future<void> signOut() async {
    try {
      if (currentUserId != null) {
        // Update user's online status to offline
        await _firestoreService.updateUserOnlineStatus(
          currentUserId!,
          isOnline: false,
        );
      }
      await _auth.signOut();
    } catch (e) {
      if (kDebugMode) {
        print('Sign out error: $e');
      }
      throw 'Failed to sign out';
    }
  }

  /// Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print('Password reset error: ${e.message}');
      }
      throw _handleAuthException(e);
    } catch (e) {
      if (kDebugMode) {
        print('Unknown password reset error: $e');
      }
      throw 'An unknown error occurred during password reset';
    }
  }

  /// Update user profile
  static Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      if (currentUser != null) {
        await currentUser!.updateDisplayName(displayName);
        await currentUser!.updatePhotoURL(photoURL);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Profile update error: $e');
      }
      throw 'Failed to update profile';
    }
  }

  /// Delete user account
  static Future<void> deleteAccount() async {
    try {
      if (currentUser != null && currentUserId != null) {
        // Delete user data from Firestore
        await _firestoreService.deleteUser(currentUserId!);

        // Delete Firebase Auth account
        await currentUser!.delete();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Account deletion error: $e');
      }
      throw 'Failed to delete account';
    }
  }

  /// Handle Firebase Auth exceptions and return user-friendly messages
  static String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email. Please register first.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please check and try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'The password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ??
            'An authentication error occurred. Please try again.';
    }
  }

  /// Check if user is signed in
  static bool get isSignedIn => currentUser != null;

  /// Get current user email
  static String? get currentUserEmail => currentUser?.email;

  /// Reload current user
  static Future<void> reloadUser() async {
    if (currentUser != null) {
      await currentUser!.reload();
    }
  }

  /// Send email verification
  static Future<void> sendEmailVerification() async {
    try {
      if (currentUser != null && !currentUser!.emailVerified) {
        await currentUser!.sendEmailVerification();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Email verification error: $e');
      }
      throw 'Failed to send email verification';
    }
  }

  /// Check if current user's email is verified
  static bool get isEmailVerified => currentUser?.emailVerified ?? false;
}
