import 'dart:ui';

import 'package:flutter/material.dart';

import '../../domain/models/pomodoro_theme.dart';

/// Translucent frosted-glass container styled for the active anime theme,
/// featuring a subtle inner sheen highlight for crisp depth over video.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.theme,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 28,
    this.blurSigma = 16,
  });

  final PomodoroTheme theme;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final topSheen = theme.isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.45);
    final bottomTint = theme.isDark
        ? Colors.black.withValues(alpha: 0.08)
        : theme.accentSoft.withValues(alpha: 0.12);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: theme.cardColor,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [topSheen, bottomTint],
            ),
            borderRadius: radius,
            border: Border.all(color: theme.cardBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: theme.isDark ? 0.28 : 0.10),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
