import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase service to handle Firebase initialization
class FirebaseService {
  static Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp(
        options: _getFirebaseOptions(),
      );
      if (kDebugMode) {
        print('Firebase initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing Firebase: $e');
      }
      rethrow;
    }
  }

  static FirebaseOptions _getFirebaseOptions() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyDR69OFdvhcQsAFHO4P3Q3oUHXCJyzTIBE',
        appId: '1:222066332087:android:d508dcebee19e8f2b35832',
        messagingSenderId: '222066332087',
        projectId: 'chatmate-a5ae4',
        storageBucket: 'chatmate-a5ae4.firebasestorage.app',
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyC...', // Replace with your iOS API key
        appId: '1:123456789:ios:...', // Replace with your iOS app ID
        messagingSenderId: '123456789', // Replace with your sender ID
        projectId: 'your-project-id', // Replace with your project ID
        storageBucket:
            'your-project-id.appspot.com', // Replace with your bucket
        iosBundleId: 'com.example.chatMate',
      );
    } else {
      return const FirebaseOptions(
        apiKey: 'AIzaSyC...', // Replace with your web API key
        appId: '1:123456789:web:...', // Replace with your web app ID
        messagingSenderId: '123456789', // Replace with your sender ID
        projectId: 'your-project-id', // Replace with your project ID
        authDomain: 'your-project-id.firebaseapp.com',
        storageBucket: 'your-project-id.appspot.com',
      );
    }
  }
}
