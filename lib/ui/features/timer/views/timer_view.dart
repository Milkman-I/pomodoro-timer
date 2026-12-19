import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/pomodoro_theme.dart';
import '../../../../domain/models/timer_models.dart';
import '../../../core/glass_card.dart';
import '../view_models/music_view_model.dart';
import '../view_models/timer_view_model.dart';
import 'music_player_bar.dart';
import 'theme_picker_sheet.dart';
import 'timer_settings_dialog.dart';

/// Landscape-first Timer tab that leaves the animated 16:9 anime video open
/// and readable, with session cycle dots, gentle running glow, haptics, and
/// a one-tap Zen mode to admire the animated scene while focusing.
class TimerView extends StatefulWidget {
  const TimerView({
    super.key,
    required this.timer,
    required this.music,
  });

  final TimerViewModel timer;
  final MusicViewModel music;

  @override
  State<TimerView> createState() => _TimerViewState();
}

class _TimerViewState extends State<TimerView>
    with SingleTickerProviderStateMixin {
  bool _zenMode = false;
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    if (widget.timer.isRunning) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant TimerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.timer.isRunning && !_glowController.isAnimating) {
      _glowController.repeat(reverse: true);
    } else if (!widget.timer.isRunning && _glowController.isAnimating) {
      _glowController.animateTo(0, duration: const Duration(milliseconds: 400));
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  void _toggleZenMode() {
    HapticFeedback.selectionClick();
    setState(() => _zenMode = !_zenMode);
  }

  @override
  Widget build(BuildContext context) {
    final timer = widget.timer;
    final music = widget.music;
    final theme = timer.theme;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _zenMode ? _toggleZenMode : null,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 74),
          child: Column(
            children: [
              // Top bar: theme pill + action icons (fades gently in Zen mode)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 280),
                opacity: _zenMode ? 0.0 : 1.0,
                child: IgnorePointer(
                  ignoring: _zenMode,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          showThemePickerSheet(
                            context,
                            activeTheme: theme,
                            onSelectTheme: timer.setTheme,
                          );
                        },
                        child: GlassCard(
                          theme: theme,
                          borderRadius: 20,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.palette_rounded,
                                size: 17,
                                color: theme.accent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                theme.name,
                                style: TextStyle(
                                  color: theme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.expand_more_rounded,
                                size: 16,
                                color: theme.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      _TopCircleButton(
                        theme: theme,
                        icon: Icons.visibility_off_outlined,
                        tooltip: 'Zen mode (hide controls)',
                        onTap: _toggleZenMode,
                      ),
                      const SizedBox(width: 8),
                      _TopCircleButton(
                        theme: theme,
                        icon: Icons.library_music_rounded,
                        tooltip: 'Music folder & order',
                        onTap: () {
                          HapticFeedback.selectionClick();
                          showMusicLibrarySheet(context, theme, music);
                        },
                      ),
                      const SizedBox(width: 8),
                      _TopCircleButton(
                        theme: theme,
                        icon: Icons.tune_rounded,
                        tooltip: 'Timer settings',
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          final updated = await showTimerSettingsDialog(
                            context,
                            theme: theme,
                            current: timer.config,
                          );
                          if (updated != null) {
                            await timer.updateConfig(updated);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Main wide landscape content
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _zenMode
                          ? _buildZenClock(theme, timer)
                          : _buildFullControls(theme, timer, music),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZenClock(PomodoroTheme theme, TimerViewModel timer) {
    return GlassCard(
      key: const ValueKey('zen_clock'),
      theme: theme,
      borderRadius: 34,
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            timer.phase.label,
            style: TextStyle(
              color: theme.accent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            timer.formattedTime,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 64,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap anywhere to show controls',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullControls(
    PomodoroTheme theme,
    TimerViewModel timer,
    MusicViewModel music,
  ) {
    return Row(
      key: const ValueKey('full_controls'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left: glowing circular countdown ring + cycle dots
        Expanded(
          flex: 5,
          child: Center(
            child: SingleChildScrollView(
              child: GlassCard(
                theme: theme,
                borderRadius: 34,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 186,
                      height: 186,
                      child: AnimatedBuilder(
                        animation: _glowController,
                        builder: (context, child) {
                          return CustomPaint(
                            painter: _CountdownRingPainter(
                              progress: timer.progress,
                              trackColor: theme.accentSoft.withValues(
                                alpha: theme.isDark ? 0.25 : 0.65,
                              ),
                              progressColor: theme.accent,
                              pulse: timer.isRunning
                                  ? _glowController.value
                                  : 0,
                            ),
                            child: child,
                          );
                        },
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Session ${timer.currentSessionNumber}',
                                style: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                timer.formattedTime,
                                style: TextStyle(
                                  color: theme.textPrimary,
                                  fontSize: 46,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                timer.phase.hint,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Session cycle progress dots (towards Long Break)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        timer.config.sessionsBeforeLongBreak,
                        (index) {
                          final completed = index < timer.completedFocusInCycle;
                          final isCurrent =
                              index == timer.completedFocusInCycle &&
                              timer.phase == TimerPhase.focus;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isCurrent ? 18 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: completed
                                  ? theme.accent
                                  : isCurrent
                                      ? theme.accent.withValues(alpha: 0.55)
                                      : theme.textSecondary.withValues(
                                          alpha: 0.25,
                                        ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        // Right: phase pills, playback controls & folder music bar
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassCard(
                  theme: theme,
                  borderRadius: 28,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: TimerPhase.values.map((p) {
                          final active = timer.phase == p;
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              timer.selectPhase(p);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? theme.accent
                                    : theme.accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                p.label,
                                style: TextStyle(
                                  color: active
                                      ? Colors.white
                                      : theme.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ControlCircleButton(
                            theme: theme,
                            icon: Icons.replay_rounded,
                            tooltip: 'Reset',
                            onTap: () {
                              HapticFeedback.lightImpact();
                              timer.reset();
                            },
                          ),
                          const SizedBox(width: 14),
                          ElevatedButton.icon(
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              timer.toggleStartPause();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.accent,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 26,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                            ),
                            icon: Icon(
                              timer.isRunning
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 24,
                            ),
                            label: Text(
                              timer.isRunning ? 'Pause' : 'Start',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          _ControlCircleButton(
                            theme: theme,
                            icon: Icons.skip_next_rounded,
                            tooltip: 'Skip phase',
                            onTap: () {
                              HapticFeedback.lightImpact();
                              timer.skip();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                MusicPlayerBar(theme: theme, music: music),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopCircleButton extends StatelessWidget {
  const _TopCircleButton({
    required this.theme,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final PomodoroTheme theme;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          theme: theme,
          borderRadius: 20,
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: theme.textPrimary),
        ),
      ),
    );
  }
}

class _ControlCircleButton extends StatelessWidget {
  const _ControlCircleButton({
    required this.theme,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final PomodoroTheme theme;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onTap,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: theme.accent.withValues(alpha: 0.18),
        foregroundColor: theme.textPrimary,
        minimumSize: const Size(44, 44),
      ),
      icon: Icon(icon, size: 21),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  const _CountdownRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.pulse,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) / 2) - 10;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    final sweep = (progress.clamp(0.0, 1.0)) * 2 * pi;
    if (sweep > 0) {
      final glowAlpha = 0.25 + (pulse * 0.28);
      final glowWidth = 14 + (pulse * 5);
      final glowPaint = Paint()
        ..color = progressColor.withValues(alpha: glowAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = glowWidth
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        sweep,
        false,
        glowPaint,
      );

      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        sweep,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.progressColor != progressColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.pulse != pulse;
}
