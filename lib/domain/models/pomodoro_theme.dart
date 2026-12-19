import 'package:flutter/material.dart';

/// Visual styling and asset reference for one of the 6 cute anime themes.
class PomodoroTheme {
  const PomodoroTheme({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.assetPath,
    this.videoPath,
    required this.accent,
    required this.accentSoft,
    required this.cardColor,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.scrimColor,
    required this.isDark,
  });

  final String id;
  final String name;
  final String subtitle;
  final String assetPath;
  final String? videoPath;
  final Color accent;
  final Color accentSoft;
  final Color cardColor;
  final Color cardBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color scrimColor;
  final bool isDark;
}
