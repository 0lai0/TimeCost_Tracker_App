// lib/app_theme.dart
import 'package:flutter/material.dart';

enum ThemeType {
  blue,
  purple,
  green,
  orange,
  pink,
}

class ColorScheme {
  final Color primaryColor;
  final Color secondaryColor;
  final Color successColor;
  final Color warningColor;
  final Color dangerColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color bgPrimary;
  final Color bgSecondary;
  final Color borderColor;
  final String name;
  final IconData icon;

  const ColorScheme({
    required this.primaryColor,
    required this.secondaryColor,
    required this.successColor,
    required this.warningColor,
    required this.dangerColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.bgPrimary,
    required this.bgSecondary,
    required this.borderColor,
    required this.name,
    required this.icon,
  });
}

class AppTheme {
  static ThemeType _currentTheme = ThemeType.blue;
  
  static final Map<ThemeType, ColorScheme> _themes = {
    ThemeType.blue: const ColorScheme(
      primaryColor: Color(0xFF667eea),
      secondaryColor: Color(0xFF764ba2),
      successColor: Color(0xFF10b981),
      warningColor: Color(0xFFf59e0b),
      dangerColor: Color(0xFFef4444),
      textPrimary: Color(0xFF1f2937),
      textSecondary: Color(0xFF6b7280),
      bgPrimary: Color(0xFFf8fafc),
      bgSecondary: Colors.white,
      borderColor: Color(0xFFe5e7eb),
      name: '藍色主題',
      icon: Icons.water_drop,
    ),
    ThemeType.purple: const ColorScheme(
      primaryColor: Color(0xFF8b5cf6),
      secondaryColor: Color(0xFFa855f7),
      successColor: Color(0xFF10b981),
      warningColor: Color(0xFFf59e0b),
      dangerColor: Color(0xFFef4444),
      textPrimary: Color(0xFF1f2937),
      textSecondary: Color(0xFF6b7280),
      bgPrimary: Color(0xFFf8fafc),
      bgSecondary: Colors.white,
      borderColor: Color(0xFFe5e7eb),
      name: '紫色主題',
      icon: Icons.auto_awesome,
    ),
    ThemeType.green: const ColorScheme(
      primaryColor: Color(0xFF059669),
      secondaryColor: Color(0xFF10b981),
      successColor: Color(0xFF10b981),
      warningColor: Color(0xFFf59e0b),
      dangerColor: Color(0xFFef4444),
      textPrimary: Color(0xFF1f2937),
      textSecondary: Color(0xFF6b7280),
      bgPrimary: Color(0xFFf8fafc),
      bgSecondary: Colors.white,
      borderColor: Color(0xFFe5e7eb),
      name: '綠色主題',
      icon: Icons.eco,
    ),
    ThemeType.orange: const ColorScheme(
      primaryColor: Color(0xFFea580c),
      secondaryColor: Color(0xFFf97316),
      successColor: Color(0xFF10b981),
      warningColor: Color(0xFFf59e0b),
      dangerColor: Color(0xFFef4444),
      textPrimary: Color(0xFF1f2937),
      textSecondary: Color(0xFF6b7280),
      bgPrimary: Color(0xFFf8fafc),
      bgSecondary: Colors.white,
      borderColor: Color(0xFFe5e7eb),
      name: '橙色主題',
      icon: Icons.local_fire_department,
    ),
    ThemeType.pink: const ColorScheme(
      primaryColor: Color(0xFFec4899),
      secondaryColor: Color(0xFFf472b6),
      successColor: Color(0xFF10b981),
      warningColor: Color(0xFFf59e0b),
      dangerColor: Color(0xFFef4444),
      textPrimary: Color(0xFF1f2937),
      textSecondary: Color(0xFF6b7280),
      bgPrimary: Color(0xFFf8fafc),
      bgSecondary: Colors.white,
      borderColor: Color(0xFFe5e7eb),
      name: '粉色主題',
      icon: Icons.favorite,
    ),
  };

  static ColorScheme get currentScheme => _themes[_currentTheme]!;
  static ThemeType get currentTheme => _currentTheme;
  static List<ThemeType> get availableThemes => _themes.keys.toList();
  
  static void setTheme(ThemeType theme) {
    _currentTheme = theme;
  }
  
  static ColorScheme getScheme(ThemeType theme) => _themes[theme]!;

  // 向後兼容的靜態屬性
  static Color get primaryColor => currentScheme.primaryColor;
  static Color get secondaryColor => currentScheme.secondaryColor;
  static Color get successColor => currentScheme.successColor;
  static Color get warningColor => currentScheme.warningColor;
  static Color get dangerColor => currentScheme.dangerColor;
  static Color get textPrimary => currentScheme.textPrimary;
  static Color get textSecondary => currentScheme.textSecondary;
  static Color get bgPrimary => currentScheme.bgPrimary;
  static Color get bgSecondary => currentScheme.bgSecondary;
  static Color get borderColor => currentScheme.borderColor;
}