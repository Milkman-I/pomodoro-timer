import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/music_models.dart';
import '../../../../domain/models/pomodoro_theme.dart';
import '../../../core/glass_card.dart';
import '../view_models/music_view_model.dart';

/// Compact translucent music control bar shown on the Timer tab, plus an
/// expandable sheet for picking a folder, toggling order/shuffle, and volume.
class MusicPlayerBar extends StatelessWidget {
  const MusicPlayerBar({
    super.key,
    required this.theme,
    required this.music,
  });

  final PomodoroTheme theme;
  final MusicViewModel music;

  @override
  Widget build(BuildContext context) {
    final track = music.currentTrack;
    final subtitle = music.isLoading
        ? 'Scanning folder…'
        : track != null
            ? track.displayTitle
            : (music.errorMessage ?? 'Tap to choose music folder');

    return GlassCard(
      theme: theme,
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          InkWell(
            onTap: () => showMusicLibrarySheet(context, theme, music),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.accent.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: music.isPlaying
                  ? _MiniEqualizer(color: theme.accent)
                  : Icon(
                      Icons.music_note_rounded,
                      size: 19,
                      color: theme.accent,
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showMusicLibrarySheet(context, theme, music),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    music.hasFolder
                        ? '${music.folderName} · ${music.playMode.label}'
                        : 'Local folder music',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _MiniIconBtn(
            icon: Icons.skip_previous_rounded,
            color: theme.textPrimary,
            onPressed: music.hasFolder ? music.previous : null,
            tooltip: 'Previous track',
          ),
          _MiniIconBtn(
            icon: music.isPlaying
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
            color: theme.accent,
            size: 26,
            onPressed: music.togglePlayPause,
            tooltip: music.isPlaying ? 'Pause music' : 'Play music',
          ),
          _MiniIconBtn(
            icon: Icons.skip_next_rounded,
            color: theme.textPrimary,
            onPressed: music.hasFolder ? music.next : null,
            tooltip: 'Next track',
          ),
          _MiniIconBtn(
            icon: music.playMode == MusicPlayMode.shuffled
                ? Icons.shuffle_rounded
                : Icons.repeat_rounded,
            color: music.playMode == MusicPlayMode.shuffled
                ? theme.accent
                : theme.textSecondary,
            size: 19,
            onPressed: music.togglePlayMode,
            tooltip: music.playMode == MusicPlayMode.shuffled
                ? 'Shuffled (tap for In Order)'
                : 'In Order (tap for Shuffled)',
          ),
        ],
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({
    required this.icon,
    required this.color,
    required this.onPressed,
    required this.tooltip,
    this.size = 21,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onPressed!();
            },
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(4),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      icon: Icon(
        icon,
        size: size,
        color: onPressed == null ? color.withValues(alpha: 0.35) : color,
      ),
    );
  }
}

class _MiniEqualizer extends StatefulWidget {
  const _MiniEqualizer({required this.color});

  final Color color;

  @override
  State<_MiniEqualizer> createState() => _MiniEqualizerState();
}

class _MiniEqualizerState extends State<_MiniEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final v = _controller.value;
        final h1 = 6.0 + 10.0 * v;
        final h2 = 16.0 - 9.0 * v;
        final h3 = 8.0 + 8.0 * (1 - (v - 0.5).abs() * 2);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [h1, h2, h3].map((h) {
            return Container(
              width: 3,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

Future<void> showMusicLibrarySheet(
  BuildContext context,
  PomodoroTheme theme,
  MusicViewModel music,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 680),
    builder: (ctx) {
      return ListenableBuilder(
        listenable: music,
        builder: (context, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SingleChildScrollView(
                child: GlassCard(
                  theme: theme,
                  borderRadius: 28,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.library_music_rounded, color: theme.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Background Music',
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: music.pickFolder,
                          icon: const Icon(Icons.folder_open_rounded, size: 18),
                          label: Text(music.hasFolder ? 'Change' : 'Pick Folder'),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (music.folderName != null)
                      Text(
                        'Folder: ${music.folderName} (${music.tracks.length} tracks)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    if (music.errorMessage != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        music.errorMessage!,
                        style: TextStyle(
                          color: theme.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          'Order',
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('In Order'),
                          selected: music.playMode == MusicPlayMode.inOrder,
                          onSelected: (_) {
                            if (music.playMode != MusicPlayMode.inOrder) {
                              music.togglePlayMode();
                            }
                          },
                          selectedColor: theme.accent.withValues(alpha: 0.28),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Shuffled'),
                          selected: music.playMode == MusicPlayMode.shuffled,
                          onSelected: (_) {
                            if (music.playMode != MusicPlayMode.shuffled) {
                              music.togglePlayMode();
                            }
                          },
                          selectedColor: theme.accent.withValues(alpha: 0.28),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.volume_up_rounded,
                          size: 20,
                          color: theme.textSecondary,
                        ),
                        Expanded(
                          child: Slider(
                            value: music.volume,
                            activeColor: theme.accent,
                            onChanged: music.setVolume,
                          ),
                        ),
                        Text(
                          '${(music.volume * 100).round()}%',
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (music.tracks.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: music.tracks.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            color: theme.cardBorder.withValues(alpha: 0.35),
                          ),
                          itemBuilder: (context, index) {
                            final track = music.tracks[index];
                            final active = music.currentTrack?.uri == track.uri;
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              leading: Icon(
                                active && music.isPlaying
                                    ? Icons.graphic_eq_rounded
                                    : Icons.audiotrack_rounded,
                                color: active
                                    ? theme.accent
                                    : theme.textSecondary,
                                size: 18,
                              ),
                              title: Text(
                                track.displayTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: active
                                      ? theme.accent
                                      : theme.textPrimary,
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                              onTap: () => music.playTrackAt(index),
                            );
                          },
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      Center(
                        child: FilledButton.icon(
                          onPressed: music.pickFolder,
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.accent,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.folder_rounded),
                          label: const Text('Select Music Folder'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ),
          );
        },
      );
    },
  );
}
