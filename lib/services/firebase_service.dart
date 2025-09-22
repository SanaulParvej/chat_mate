import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase service to handle Firebase initialization
class FirebaseService {
  static Future<void> initializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: _getFirebaseOptions(),
        );
        if (kDebugMode) {
          print('Firebase initialized successfully');
        }
      } else {
        if (kDebugMode) {
          print('Firebase already initialized');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing Firebase: $e');
        print('App will run without Firebase services');
      }
      // Don't rethrow - allow app to run without Firebase
    }
  }

  static FirebaseOptions _getFirebaseOptions() {
    // IMPORTANT: Replace these placeholder values with your actual Firebase configuration
    // BEFORE publishing to production. For security, consider using environment variables
    // or Firebase hosting for production deployments.

    if (defaultTargetPlatform == TargetPlatform.android) {
      return const FirebaseOptions(
        apiKey: 'YOUR_ANDROID_API_KEY', // Replace with your Android API key
        appId: 'YOUR_ANDROID_APP_ID', // Replace with your Android app ID
        messagingSenderId:
            'YOUR_MESSAGING_SENDER_ID', // Replace with your sender ID
        projectId: 'YOUR_PROJECT_ID', // Replace with your project ID
        storageBucket:
            'YOUR_STORAGE_BUCKET', // Replace with your storage bucket
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const FirebaseOptions(
        apiKey: 'YOUR_IOS_API_KEY', // Replace with your iOS API key
        appId: 'YOUR_IOS_APP_ID', // Replace with your iOS app ID
        messagingSenderId:
            'YOUR_MESSAGING_SENDER_ID', // Replace with your sender ID
        projectId: 'YOUR_PROJECT_ID', // Replace with your project ID
        storageBucket:
            'YOUR_STORAGE_BUCKET', // Replace with your storage bucket
        iosBundleId: 'com.yourcompany.yourapp', // Replace with your bundle ID
      );
    } else {
      return const FirebaseOptions(
        apiKey: 'YOUR_WEB_API_KEY', // Replace with your web API key
        appId: 'YOUR_WEB_APP_ID', // Replace with your web app ID
        messagingSenderId:
            'YOUR_MESSAGING_SENDER_ID', // Replace with your sender ID
        projectId: 'YOUR_PROJECT_ID', // Replace with your project ID
        authDomain: 'YOUR_AUTH_DOMAIN', // Replace with your auth domain
        storageBucket:
            'YOUR_STORAGE_BUCKET', // Replace with your storage bucket
      );
    }
  }
}
