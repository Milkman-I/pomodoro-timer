import 'dart:math';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../domain/models/pomodoro_theme.dart';

/// Full-bleed looping video background for the active theme, with the theme's
/// poster image shown instantly while the video initializes (or as fallback in
/// tests / unsupported environments).
class AnimatedThemeBackground extends StatefulWidget {
  const AnimatedThemeBackground({
    super.key,
    required this.theme,
    this.extraDim = false,
  });

  final PomodoroTheme theme;
  final bool extraDim;

  @override
  State<AnimatedThemeBackground> createState() =>
      _AnimatedThemeBackgroundState();
}

class _AnimatedThemeBackgroundState extends State<AnimatedThemeBackground>
    with TickerProviderStateMixin {
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  String? _loadedVideoPath;

  late final AnimationController _particleController;
  late final AnimationController _kenBurnsController;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    _kenBurnsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat(reverse: true);

    final rng = Random(20261219);
    _particles = List.generate(28, (i) {
      return _Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        speed: 0.35 + rng.nextDouble() * 0.9,
        size: 0.5 + rng.nextDouble() * 1.1,
        phase: rng.nextDouble() * pi * 2,
        drift: 0.02 + rng.nextDouble() * 0.06,
      );
    });

    _initVideoForTheme(widget.theme);
  }

  @override
  void didUpdateWidget(covariant AnimatedThemeBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.theme.videoPath != widget.theme.videoPath) {
      _initVideoForTheme(widget.theme);
    }
  }

  Future<void> _initVideoForTheme(PomodoroTheme theme) async {
    final path = theme.videoPath;
    if (path == _loadedVideoPath && _videoController != null) return;
    _loadedVideoPath = path;

    final previous = _videoController;
    _videoController = null;
    if (_videoReady && mounted) {
      setState(() => _videoReady = false);
      _resumeFallbackAnimations();
    }
    await previous?.dispose();

    if (path == null || path.isEmpty) return;

    try {
      final controller = VideoPlayerController.asset(
        path,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      await controller.initialize();
      if (!mounted || _loadedVideoPath != path) {
        await controller.dispose();
        return;
      }
      await controller.setVolume(0);
      await controller.setLooping(true);
      await controller.play();
      _pauseFallbackAnimations();
      setState(() {
        _videoController = controller;
        _videoReady = true;
      });
    } catch (_) {
      // Gracefully keep showing the theme's poster image when video playback
      // is unavailable (e.g., widget tests or missing codec).
      if (mounted && _loadedVideoPath == path) {
        _resumeFallbackAnimations();
        setState(() => _videoReady = false);
      }
    }
  }

  void _pauseFallbackAnimations() {
    if (_particleController.isAnimating) _particleController.stop();
    if (_kenBurnsController.isAnimating) _kenBurnsController.stop();
  }

  void _resumeFallbackAnimations() {
    if (!_particleController.isAnimating) _particleController.repeat();
    if (!_kenBurnsController.isAnimating) {
      _kenBurnsController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _particleController.dispose();
    _kenBurnsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final controller = _videoController;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Instant poster image (also serves as fallback if video fails).
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _videoReady && controller != null && controller.value.isInitialized
              ? SizedBox.expand(
                  key: ValueKey('video_${theme.id}'),
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: controller.value.size.width,
                      height: controller.value.size.height,
                      child: VideoPlayer(controller),
                    ),
                  ),
                )
              : AnimatedBuilder(
                  key: ValueKey('img_${theme.id}'),
                  animation: _kenBurnsController,
                  builder: (context, child) {
                    final t = Curves.easeInOutSine.transform(
                      _kenBurnsController.value,
                    );
                    final scale = 1.04 + (t * 0.06);
                    final dx = (t - 0.5) * 12;
                    final dy = (0.5 - t) * 8;
                    return Transform.translate(
                      offset: Offset(dx, dy),
                      child: Transform.scale(scale: scale, child: child),
                    );
                  },
                  child: Image.asset(
                    theme.assetPath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stack) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [theme.accentSoft, theme.accent],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        // Subtle ambient sparkle/particles only when falling back to static image.
        if (!_videoReady)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _particleController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ThemeParticlePainter(
                    accentSoft: theme.accentSoft,
                    progress: _particleController.value,
                    particles: _particles,
                  ),
                );
              },
            ),
          ),
        // Soft scrim for crisp text legibility.
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          color: widget.extraDim
              ? (theme.isDark
                    ? Colors.black.withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.34))
              : theme.scrimColor,
        ),
      ],
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.phase,
    required this.drift,
  });

  final double x;
  final double y;
  final double speed;
  final double size;
  final double phase;
  final double drift;
}

class _ThemeParticlePainter extends CustomPainter {
  const _ThemeParticlePainter({
    required this.accentSoft,
    required this.progress,
    required this.particles,
  });

  final Color accentSoft;
  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * pi * 2;
    for (final p in particles) {
      final px =
          ((p.x + sin(t * p.speed + p.phase) * p.drift) % 1.0) * size.width;
      final py = ((p.y - progress * p.speed * 0.5) % 1.0) * size.height;
      final glow = 0.25 + 0.55 * (0.5 + 0.5 * sin(t * 2.0 + p.phase));
      final paint = Paint()
        ..color = accentSoft.withValues(alpha: glow * 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(Offset(px, py), 2.5 + 3.5 * p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ThemeParticlePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
