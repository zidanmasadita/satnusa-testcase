import 'package:flutter/material.dart';

class AppColors {
  // Background
  static const Color background = Color(0xFFF0EDE6);
  static const Color surface = Color(0xFFFFFFFF);

  // Primary accent
  static const Color red = Color(0xFFD32F2F);
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color mutedText = Color(0xFF777777);
  static const Color subtleText = Color(0xFF999999);

  // Avatar card colors
  static const List<Color> avatarBg = [
    Color(0xFFFFF9C4),
    Color(0xFFBBDEFB),
    Color(0xFFC8E6C9),
    Color(0xFFF8BBD0),
    Color(0xFFE1BEE7),
    Color(0xFFFFCCBC),
    Color(0xFFB2EBF2),
    Color(0xFFDCEDC8),
  ];

  static const List<Color> avatarText = [
    Color(0xFF8D6E00),
    Color(0xFF1565C0),
    Color(0xFF2E7D32),
    Color(0xFFAD1457),
    Color(0xFF6A1B9A),
    Color(0xFFBF360C),
    Color(0xFF00838F),
    Color(0xFF558B2F),
  ];

  // Post card accent colors
  static const List<Color> postAccent = [
    Color(0xFFBBDEFB),
    Color(0xFFC8E6C9),
    Color(0xFFF8BBD0),
    Color(0xFFE1BEE7),
    Color(0xFFFFCCBC),
    Color(0xFFFFF9C4),
    Color(0xFFB2EBF2),
    Color(0xFFDCEDC8),
  ];

  static const List<Color> postBadgeText = [
    Color(0xFF1565C0),
    Color(0xFF2E7D32),
    Color(0xFFAD1457),
    Color(0xFF6A1B9A),
    Color(0xFFBF360C),
    Color(0xFF8D6E00),
    Color(0xFF00838F),
    Color(0xFF558B2F),
  ];

  static Color avatarBgAt(int index) => avatarBg[index % avatarBg.length];
  static Color avatarTextAt(int index) => avatarText[index % avatarText.length];
  static Color postAccentAt(int index) => postAccent[index % postAccent.length];
  static Color postBadgeTextAt(int index) =>
      postBadgeText[index % postBadgeText.length];
}
