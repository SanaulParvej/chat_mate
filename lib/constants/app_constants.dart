import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'ChatMate';
  static const String appVersion = '1.0.0';
  static const String splashTitle = 'Welcome to ChatMate';
  static const String splashSubtitle = 'Connect with your friends';

  // Colors - WhatsApp inspired
  static const Color primaryColor = Color(0xFF075E54); // WhatsApp dark green
  static const Color primaryVariant = Color(0xFF128C7E); // WhatsApp light green
  static const Color secondaryColor = Color(0xFF25D366); // WhatsApp green
  static const Color backgroundColor =
      Color(0xFFECE5DD); // WhatsApp chat background
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color errorColor = Color(0xFFB00020);

  // Additional colors for compatibility
  static const Color accentColor = secondaryColor;
  static const Color darkBackgroundColor =
      Color(0xFF0B141B); // WhatsApp dark mode
  static const Color darkSurfaceColor = Color(0xFF2A2F32); // WhatsApp dark chat

  // Chat Colors - WhatsApp style
  static const Color chatBubbleSent =
      Color(0xFFDCF8C6); // WhatsApp sent message
  static const Color chatBubbleOther =
      Color(0xFFFFFFFF); // WhatsApp received message
  static const Color chatBubbleOtherDark = Color(0xFF2A2F32);

  // WhatsApp status colors
  static const Color whatsappOnline = Color(0xFF25D366);
  static const Color whatsappOffline = Color(0xFF8696A0);

  // Text Colors - WhatsApp style
  static const Color textPrimary = Color(0xFF1f2937); // WhatsApp dark text
  static const Color textSecondary =
      Color(0xFF8696A0); // WhatsApp secondary text
  static const Color textColorPrimary = textPrimary;
  static const Color textColorSecondary = textSecondary;
  static const Color textColorDark =
      Color(0xFFE5E7EB); // WhatsApp dark mode text

  // Firebase Collection Names
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';

  // Storage Paths
  static const String profilePicturesPath = 'profile_pictures';
  static const String chatImagesPath = 'chat_images';

  // Themes - WhatsApp style
  static ThemeData lightTheme = ThemeData(
    primarySwatch: Colors.green,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: secondaryColor,
      foregroundColor: Colors.white,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.blue,
    primaryColor: primaryColor,
  );

  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  // Border Radius
  static const double borderRadius = 8.0;

  // Animation Duration
  static const Duration animationDuration = Duration(milliseconds: 300);
}
