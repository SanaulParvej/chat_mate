# ChatMate - Mini WhatsApp Flutter App

A modern, feature-rich chat application built with Flutter and Firebase, providing real-time messaging capabilities similar to WhatsApp.

## Features

### 🔐 Authentication
- Firebase Authentication with email/password
- User registration and login
- Password reset functionality
- Email verification support

### 👤 User Management
- User profile creation and editing
- Profile picture upload with Firebase Storage
- Bio and personal information
- Online/offline status tracking
- Last seen timestamps

### 💬 Real-time Chat
- One-to-one messaging
- Real-time message delivery with Firestore
- Message timestamps
- Read/unread status indicators (like WhatsApp ticks)
- Typing indicators
- Image sharing capabilities

### 🎨 Modern UI/UX
- WhatsApp-inspired chat interface
- Material Design 3 components
- Dark mode support
- Responsive design
- Custom chat bubbles
- Smooth animations

### 📱 Additional Features
- Push notifications (Firebase Cloud Messaging ready)
- Image picker for profile and chat images
- Pull-to-refresh functionality
- Error handling and loading states
- Clean architecture with Provider state management

## Architecture

This project follows a clean architecture pattern with the following structure:

```
lib/
├── constants/          # App constants and themes
├── models/            # Data models (User, Chat, Message)
├── services/          # Firebase services (Auth, Firestore, Storage)
├── providers/         # State management with Provider
├── screens/           # UI screens
│   ├── auth/         # Authentication screens
│   └── ...
├── widgets/           # Reusable UI components
├── utils/             # Utility functions
└── main.dart         # App entry point
```

## Technology Stack

- **Framework**: Flutter 3.5+
- **Backend**: Firebase
  - Authentication
  - Cloud Firestore
  - Cloud Storage
  - Cloud Messaging
- **State Management**: Provider
- **UI Components**: Material Design 3
- **Image Handling**: cached_network_image, image_picker
- **Other**: timeago, uuid, intl

## Setup Instructions

### Prerequisites
- Flutter SDK (3.5.1 or higher)
- Firebase project setup
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/chat_mate.git
   cd chat_mate
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up App Icon (Optional but Recommended)**
   
   You can use any of the following methods to set your app icon:
   
   ### Option 1: Use the Provided Chat Icon
   You can use the [chat.jpg](file:///Users/sanaulparvej/chat_mate/assets/icon/chat.jpg) file from your assets as the app icon:
   
   a. Run the automated script:
   ```bash
   chmod +x set_app_icon.sh
   ./set_app_icon.sh
   ```
   
   For detailed instructions, see [SET_CHAT_ICON_INSTRUCTIONS.md](SET_CHAT_ICON_INSTRUCTIONS.md)
   
   ### Option 2: Set a New Icon
   If you have a new icon file:
   
   a. Run the update script with your new icon:
   ```bash
   chmod +x update_icon.sh
   ./update_icon.sh path/to/your/new_icon.png
   ```
   
   For detailed instructions, see [NEW_ICON_INSTRUCTIONS.md](NEW_ICON_INSTRUCTIONS.md)
   
   ### Option 3: Custom Icon Process
   a. Create a 1024x1024 PNG icon
   b. Save it as `assets/icon/icon.png`
   c. Generate app icons for all platforms:
   ```bash
   flutter pub run flutter_launcher_icons:main
   ```
   
   For detailed instructions, see [ICON_RESIZE_INSTRUCTIONS.md](ICON_RESIZE_INSTRUCTIONS.md)

4. **Firebase Setup**
   
   a. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
   
   b. Enable the following services:
      - Authentication (Email/Password)
      - Cloud Firestore
      - Cloud Storage
      - Cloud Messaging (optional)
   
   c. Download configuration files:
      - For Android: `google-services.json` → `android/app/`
      - For iOS: `GoogleService-Info.plist` → `ios/Runner/`
   
   d. Update Firebase configuration in `lib/services/firebase_service.dart`:
   ```dart
   // Replace with your Firebase project credentials
   static FirebaseOptions _getFirebaseOptions() {
     // Add your Firebase configuration here
   }
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

### Firebase Firestore Rules

Set up the following security rules in your Firestore:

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

### Firebase Storage Rules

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

## Features in Detail

### Authentication Flow
1. Splash screen with app initialization
2. Login/Register screens with form validation
3. Profile setup after registration
4. Automatic authentication state management

### Chat Features
1. **Chat List**: Shows all conversations with last message preview
2. **Real-time Messaging**: Instant message delivery and receipt
3. **Media Sharing**: Send and receive images
4. **Status Indicators**: Online status, last seen, message read status
5. **Typing Indicators**: See when someone is typing

### Profile Management
1. **Profile Picture**: Upload and update profile photos
2. **User Information**: Name, bio, email display
3. **Privacy**: Online status visibility
4. **Account Management**: Profile editing and account deletion

## State Management

The app uses Provider for state management with two main providers:

- **AuthProvider**: Handles user authentication and profile management
- **ChatProvider**: Manages chat operations, messages, and real-time updates

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Future Enhancements

- [ ] Group chat functionality
- [ ] Voice messages
- [ ] Video calls
- [ ] Message encryption
- [ ] Story feature
- [ ] Chat backup and restore
- [ ] Multiple device support
- [ ] Advanced message features (reply, forward, delete)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Material Design for UI guidelines
- WhatsApp for UI/UX inspiration

---

**Note**: Remember to replace the Firebase configuration placeholders with your actual Firebase project credentials before running the app.
