import 'package:flutter/material.dart';

/// ສີຫຼັກທີ່ໃຊ້ໃນແອັບພລິເຄຊັນ
class AppColors {
  AppColors._();

  // WhatsApp Brand Colors
  static const Color primary = Color(0xFF075E54); // WhatsApp dark green
  static const Color secondary = Color(0xFF25D366); // WhatsApp light green
  static const Color accent = Color(0xFF128C7E); // WhatsApp teal

  // Chat Colors
  static const Color chatBackground = Color(0xFFECE5DD); // Chat background
  static const Color myMessageBubble = Color(0xFFDCF8C6); // My message bubble
  static const Color otherMessageBubble =
      Colors.white; // Other's message bubble
  static const Color messageSeenBlue = Color(0xFF34B7F1); // Blue tick for seen

  // Text Colors
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
  static const Color textHint = Colors.grey;
  static const Color textOnPrimary = Colors.white;

  // Background Colors
  static const Color backgroundWhite = Colors.white;
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color backgroundGrey = Color(0xFFE0E0E0);

  // Status Colors
  static const Color success = Colors.green;
  static const Color error = Colors.red;
  static const Color warning = Colors.orange;
  static const Color info = Colors.blue;

  // UI Element Colors
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFE0E0E0);
  static const Color iconGrey = Colors.grey;

  // Shadows and Overlays
  static Color shadow = Colors.black.withOpacity(0.05);
  static Color overlay = Colors.black.withOpacity(0.2);
  static Color disabled = Colors.grey.shade300;
}
