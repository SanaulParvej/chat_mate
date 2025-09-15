# Firebase Setup Guide for ChatMate

## Important Notice

**Before running the app, you MUST set up Firebase and replace the configuration.**

The current Firebase configuration in `lib/services/firebase_service.dart` contains placeholder values that will not work. Follow this guide to set up your own Firebase project.

## Step 1: Create Firebase Project

1. Go to the [Firebase Console](https://console.firebase.google.com)
2. Click "Add project"
3. Enter project name: `chat-mate` (or your preferred name)
4. Enable Google Analytics (optional)
5. Create project

## Step 2: Enable Required Services

### Authentication
1. Go to Authentication → Sign-in method
2. Enable **Email/Password** provider
3. Save changes

### Firestore Database
1. Go to Firestore Database
2. Click "Create database"
3. Start in **test mode** (for development)
4. Choose location (closest to your users)
5. Create database

### Storage
1. Go to Storage
2. Click "Get started"
3. Start in **test mode** (for development)
4. Choose location
5. Done

### Cloud Messaging (Optional)
1. Go to Cloud Messaging
2. No additional setup needed for basic functionality

## Step 3: Add Apps to Firebase Project

### For Android:
1. Click "Add app" → Android
2. Package name: `com.example.chat_mate` (or your package name)
3. Download `google-services.json`
4. Place it in `android/app/` directory

### For iOS:
1. Click "Add app" → iOS
2. Bundle ID: `com.example.chatMate` (or your bundle ID)
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory

### For Web:
1. Click "Add app" → Web
2. App nickname: `ChatMate Web`
3. Copy the configuration object

## Step 4: Update Firebase Configuration

Open `lib/services/firebase_service.dart` and replace the placeholder values:

```dart
static FirebaseOptions _getFirebaseOptions() {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return const FirebaseOptions(
      apiKey: 'YOUR_ANDROID_API_KEY',           // Replace with your Android API key
      appId: 'YOUR_ANDROID_APP_ID',             // Replace with your Android app ID
      messagingSenderId: 'YOUR_MESSAGING_SENDER_ID', // Replace with your sender ID
      projectId: 'YOUR_PROJECT_ID',             // Replace with your project ID
      storageBucket: 'YOUR_STORAGE_BUCKET',     // Replace with your storage bucket
    );
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    return const FirebaseOptions(
      apiKey: 'YOUR_IOS_API_KEY',               // Replace with your iOS API key
      appId: 'YOUR_IOS_APP_ID',                 // Replace with your iOS app ID
      messagingSenderId: 'YOUR_MESSAGING_SENDER_ID', // Replace with your sender ID
      projectId: 'YOUR_PROJECT_ID',             // Replace with your project ID
      storageBucket: 'YOUR_STORAGE_BUCKET',     // Replace with your storage bucket
      iosBundleId: 'com.example.chatMate',      // Replace with your bundle ID
    );
  } else {
    return const FirebaseOptions(
      apiKey: 'YOUR_WEB_API_KEY',               // Replace with your web API key
      appId: 'YOUR_WEB_APP_ID',                 // Replace with your web app ID
      messagingSenderId: 'YOUR_MESSAGING_SENDER_ID', // Replace with your sender ID
      projectId: 'YOUR_PROJECT_ID',             // Replace with your project ID
      authDomain: 'YOUR_AUTH_DOMAIN',           // Replace with your auth domain
      storageBucket: 'YOUR_STORAGE_BUCKET',     // Replace with your storage bucket
    );
  }
}
```

## Step 5: Set Up Security Rules

### Firestore Rules
Go to Firestore → Rules and replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null; // Allow reading other users for chat
    }
    
    // Chats collection
    match /chats/{chatId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participantIds;
      
      // Messages subcollection
      match /messages/{messageId} {
        allow read, write: if request.auth != null && 
          request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participantIds;
      }
    }
  }
}
```

### Storage Rules
Go to Storage → Rules and replace with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile pictures
    match /profile_pictures/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Chat images
    match /chat_images/{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Step 6: Test the Setup

1. Run `flutter pub get`
2. Run `flutter run`
3. Create a test account
4. Try sending messages
5. Upload a profile picture

## Troubleshooting

### Common Issues:

1. **Firebase not initialized error**
   - Make sure you've replaced all placeholder values
   - Check that configuration files are in correct locations

2. **Permission denied errors**
   - Verify Firestore and Storage rules are set correctly
   - Ensure user is authenticated before accessing data

3. **Build errors**
   - Run `flutter clean` and `flutter pub get`
   - Check that all Firebase dependencies are properly installed

### Getting Configuration Values:

1. Go to Project Settings → General
2. Scroll down to "Your apps"
3. Click on your app
4. Copy the configuration values from the SDK setup and configuration section

## Production Considerations

When deploying to production:

1. **Security Rules**: Make them more restrictive
2. **API Keys**: Consider restricting API key usage
3. **Authentication**: Enable additional providers if needed
4. **Database**: Switch from test mode to production mode
5. **Storage**: Switch from test mode to production mode

## Support

If you encounter issues:
1. Check the [Firebase documentation](https://firebase.google.com/docs)
2. Review the [FlutterFire documentation](https://firebase.flutter.dev/)
3. Check the project's GitHub issues

---

**Remember**: Never commit your actual Firebase configuration to public repositories. Use environment variables or Firebase hosting for production deployments.