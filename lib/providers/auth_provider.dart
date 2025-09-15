import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/chat_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Authentication state management using Provider
class AuthProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  ChatUser? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;

  // Getters
  ChatUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;
  String? get currentUserId => _currentUser?.uid;

  /// Initialize auth provider
  AuthProvider() {
    _initializeAuth();
  }

  /// Initialize authentication state
  void _initializeAuth() {
    // Listen to auth state changes
    AuthService.authStateChanges.listen((User? user) async {
      if (user != null) {
        await _loadCurrentUser(user.uid);
        _isAuthenticated = true;
      } else {
        _currentUser = null;
        _isAuthenticated = false;
      }
      notifyListeners();
    });
  }

  /// Load current user data from Firestore
  Future<void> _loadCurrentUser(String userId) async {
    try {
      final user = await _firestoreService.getUser(userId);
      if (user != null) {
        _currentUser = user;
        // Update online status when user data is loaded
        await _firestoreService.updateUserOnlineStatus(userId, isOnline: true);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading current user: $e');
      }
    }
  }

  /// Sign in with email and password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      if (kDebugMode) {
        print('AuthProvider: Starting sign in process for $email');
      }

      final user = await AuthService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        _currentUser = user;
        _isAuthenticated = true;

        if (kDebugMode) {
          print('User signed in successfully: ${user.email}');
        }

        return true;
      }

      if (kDebugMode) {
        print('Sign in failed: No user returned');
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      if (kDebugMode) {
        print('AuthProvider sign in error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Register with email and password
  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final user = await AuthService.registerWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
      );

      if (user != null) {
        _currentUser = user;
        _isAuthenticated = true;

        if (kDebugMode) {
          print('User registered successfully: ${user.email}');
        }

        return true;
      }

      return false;
    } catch (e) {
      _setError(e.toString());
      if (kDebugMode) {
        print('Registration error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      _setLoading(true);
      await AuthService.signOut();
      _currentUser = null;
      _isAuthenticated = false;
      _clearError();

      if (kDebugMode) {
        print('User signed out successfully');
      }
    } catch (e) {
      _setError(e.toString());
      if (kDebugMode) {
        print('Sign out error: $e');
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _clearError();

      await AuthService.resetPassword(email);

      if (kDebugMode) {
        print('Password reset email sent to: $email');
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      if (kDebugMode) {
        print('Password reset error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? name,
    String? bio,
    File? profileImage,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      if (_currentUser == null) {
        throw 'No user signed in';
      }

      String? profilePictureUrl = _currentUser!.profilePictureUrl;

      // Upload new profile picture if provided
      if (profileImage != null) {
        profilePictureUrl = await StorageService.uploadProfilePicture(
          profileImage,
          _currentUser!.uid,
        );
      }

      // Update user data
      final updatedUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        bio: bio ?? _currentUser!.bio,
        profilePictureUrl: profilePictureUrl,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.updateUser(updatedUser);
      _currentUser = updatedUser;

      if (kDebugMode) {
        print('User profile updated successfully');
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      if (kDebugMode) {
        print('Profile update error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    try {
      if (_currentUser != null) {
        await _firestoreService.updateUserOnlineStatus(
          _currentUser!.uid,
          isOnline: isOnline,
        );

        _currentUser = _currentUser!.copyWith(
          isOnline: isOnline,
          lastSeen: DateTime.now(),
        );

        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating online status: $e');
      }
    }
  }

  /// Delete account
  Future<bool> deleteAccount() async {
    try {
      _setLoading(true);
      _clearError();

      await AuthService.deleteAccount();
      _currentUser = null;
      _isAuthenticated = false;

      if (kDebugMode) {
        print('User account deleted successfully');
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      if (kDebugMode) {
        print('Account deletion error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Send email verification
  Future<bool> sendEmailVerification() async {
    try {
      _setLoading(true);
      _clearError();

      await AuthService.sendEmailVerification();

      if (kDebugMode) {
        print('Email verification sent');
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      if (kDebugMode) {
        print('Email verification error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh user data
  Future<void> refreshUserData() async {
    try {
      if (_currentUser != null) {
        final updatedUser = await _firestoreService.getUser(_currentUser!.uid);
        if (updatedUser != null) {
          _currentUser = updatedUser;
          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing user data: $e');
      }
    }
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String errorMessage) {
    _error = errorMessage;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear error manually (for UI purposes)
  void clearError() {
    _clearError();
  }

  // Removed unnecessary dispose override - parent dispose is sufficient
}
