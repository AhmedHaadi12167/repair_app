import 'package:flutter/material.dart';

class CustomerStyles {
  static const primaryColor = Color(0xFF4285F4);
  static const secondaryColor = Color(0xFF34A853);
  static const backgroundColor = Color(0xFFF5F5F5);
  static const cardColor = Colors.white;
  static const textColor = Color(0xFF333333);
  static const lightTextColor = Color(0xFF757575);

  static const titleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  static const subtitleStyle = TextStyle(
    fontSize: 16,
    color: lightTextColor,
  );

  static const buttonStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static const cardTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textColor,
  );

  static const cardSubtitleStyle = TextStyle(
    fontSize: 14,
    color: lightTextColor,
  );

  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: lightTextColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryColor),
      ),
    );
  }

  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  );

  // Add these to your existing CustomerStyles class
  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4285F4), Color(0xFF34A853)],
  );

  static const headerTextStyle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const headerSubtitleStyle = TextStyle(
    fontSize: 14,
    color: Colors.white70,
  );

  static const notificationBadgeStyle = BoxDecoration(
    color: Colors.red,
    shape: BoxShape.circle,
  );

  static ButtonStyle logoutButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.red[100],
    foregroundColor: Colors.red,
    minimumSize: const Size(double.infinity, 50),
  );


}

