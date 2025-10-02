import 'package:flutter/material.dart';

enum ColorThemeType {
  classic,
  ocean,
  sunset,
  forest,
  lavender,
  coral,
  mint,
  rose,
  gold,
  silver,
}

class ColorTheme {
  final ColorThemeType type;
  final Color cardColor;
  final Color textColor;
  final Color wishButtonColor;
  final Color wishButtonTextColor;
  final String name;

  const ColorTheme({
    required this.type,
    required this.cardColor,
    required this.textColor,
    required this.wishButtonColor,
    required this.wishButtonTextColor,
    required this.name,
  });

  static const List<ColorTheme> predefinedThemes = [
    ColorTheme(
      type: ColorThemeType.classic,
      name: 'Classic',
      cardColor: Color(0xFFF5F5F5),
      textColor: Color(0xFF333333),
      wishButtonColor: Color(0xFFFF5722),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.ocean,
      name: 'Ocean',
      cardColor: Color(0xFFE3F2FD),
      textColor: Color(0xFF1565C0),
      wishButtonColor: Color(0xFF0277BD),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.sunset,
      name: 'Sunset',
      cardColor: Color(0xFFFFF3E0),
      textColor: Color(0xFFE65100),
      wishButtonColor: Color(0xFFFF9800),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.forest,
      name: 'Forest',
      cardColor: Color(0xFFE8F5E8),
      textColor: Color(0xFF2E7D32),
      wishButtonColor: Color(0xFF4CAF50),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.lavender,
      name: 'Lavender',
      cardColor: Color(0xFFF3E5F5),
      textColor: Color(0xFF7B1FA2),
      wishButtonColor: Color(0xFF9C27B0),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.coral,
      name: 'Coral',
      cardColor: Color(0xFFFFEBEE),
      textColor: Color(0xFFC62828),
      wishButtonColor: Color(0xFFE91E63),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.mint,
      name: 'Mint',
      cardColor: Color(0xFFE0F2F1),
      textColor: Color(0xFF00695C),
      wishButtonColor: Color(0xFF00BCD4),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.rose,
      name: 'Rose',
      cardColor: Color(0xFFFCE4EC),
      textColor: Color(0xFFAD1457),
      wishButtonColor: Color(0xFFE91E63),
      wishButtonTextColor: Colors.white,
    ),
    ColorTheme(
      type: ColorThemeType.gold,
      name: 'Gold',
      cardColor: Color(0xFFFFF8E1),
      textColor: Color(0xFFF57F17),
      wishButtonColor: Color(0xFFFFC107),
      wishButtonTextColor: Colors.black87,
    ),
    ColorTheme(
      type: ColorThemeType.silver,
      name: 'Silver',
      cardColor: Color(0xFFF5F5F5),
      textColor: Color(0xFF616161),
      wishButtonColor: Color(0xFF9E9E9E),
      wishButtonTextColor: Colors.white,
    ),
  ];

  static ColorTheme getThemeByType(ColorThemeType type) {
    return predefinedThemes.firstWhere(
      (theme) => theme.type == type,
      orElse: () => predefinedThemes.first, // Default to classic
    );
  }

  // Convert to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'type': type.index,
      'cardColor': cardColor.value,
      'textColor': textColor.value,
      'wishButtonColor': wishButtonColor.value,
      'wishButtonTextColor': wishButtonTextColor.value,
      'name': name,
    };
  }

  // Create from Map
  factory ColorTheme.fromMap(Map<String, dynamic> map) {
    return ColorTheme(
      type: ColorThemeType.values[map['type'] ?? 0],
      cardColor: Color(map['cardColor'] ?? 0xFFF5F5F5),
      textColor: Color(map['textColor'] ?? 0xFF333333),
      wishButtonColor: Color(map['wishButtonColor'] ?? 0xFFFF5722),
      wishButtonTextColor: Color(map['wishButtonTextColor'] ?? 0xFFFFFFFF),
      name: map['name'] ?? 'Classic',
    );
  }
}
