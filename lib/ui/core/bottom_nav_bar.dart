import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/models/pomodoro_theme.dart';
import 'glass_card.dart';

/// Cozy floating 2-tab navigation pill (Timer & Progress only).
class CozyBottomNavBar extends StatelessWidget {
  const CozyBottomNavBar({
    super.key,
    required this.theme,
    required this.selectedIndex,
    required this.onSelected,
  });

  final PomodoroTheme theme;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: GlassCard(
            theme: theme,
            borderRadius: 32,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: _NavTabButton(
                    theme: theme,
                    icon: Icons.timer_rounded,
                    label: 'Timer',
                    selected: selectedIndex == 0,
                    onTap: () => onSelected(0),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _NavTabButton(
                    theme: theme,
                    icon: Icons.bar_chart_rounded,
                    label: 'Progress',
                    selected: selectedIndex == 1,
                    onTap: () => onSelected(1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.theme,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final PomodoroTheme theme;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeBg = theme.accent.withValues(alpha: theme.isDark ? 0.30 : 0.22);
    final fg = selected ? theme.textPrimary : theme.textSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? theme.accent : fg,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
