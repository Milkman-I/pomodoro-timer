import 'dart:math';

import 'package:anime_pomodoro/domain/models/music_models.dart';
import 'package:anime_pomodoro/domain/models/timer_models.dart';
import 'package:anime_pomodoro/ui/core/theme_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final tracks = [
    const MusicTrack(name: '01_sakura.mp3', uri: 'content://1'),
    const MusicTrack(name: '02_rain.m4a', uri: 'content://2'),
    const MusicTrack(name: '03_moon.flac', uri: 'content://3'),
    const MusicTrack(name: '04_tea.wav', uri: 'content://4'),
  ];

  group('ThemeRegistry', () {
    test('contains exactly 6 unique themes', () {
      expect(ThemeRegistry.themes.length, 6);
      final ids = ThemeRegistry.themes.map((t) => t.id).toSet();
      expect(ids.length, 6);
    });

    test('falls back to first theme for unknown id', () {
      expect(ThemeRegistry.byId('unknown_id').id, 'cat_sunset');
    });

    test('every theme has both poster image and looping video', () {
      for (final theme in ThemeRegistry.themes) {
        expect(theme.assetPath, endsWith('.jpg'));
        expect(theme.videoPath, endsWith('.mp4'));
      }
    });
  });

  group('PlaylistQueue', () {
    test('plays sequentially and loops in order mode', () {
      final queue = PlaylistQueue(tracks: tracks, mode: MusicPlayMode.inOrder);
      expect(queue.currentTrack?.name, '01_sakura.mp3');
      expect(queue.next()?.name, '02_rain.m4a');
      expect(queue.next()?.name, '03_moon.flac');
      expect(queue.next()?.name, '04_tea.wav');
      expect(queue.next()?.name, '01_sakura.mp3');
      expect(queue.previous()?.name, '04_tea.wav');
    });

    test('shuffle visits every track once before repeating', () {
      final queue = PlaylistQueue(
        tracks: tracks,
        mode: MusicPlayMode.shuffled,
        random: Random(42),
      );
      final seen = <String>{queue.currentTrack!.uri};
      for (var i = 0; i < tracks.length - 1; i++) {
        seen.add(queue.next()!.uri);
      }
      expect(seen.length, tracks.length);

      // Crossing cycle boundary should not repeat the last track immediately.
      final lastOfCycle = queue.currentTrack!.uri;
      final firstOfNext = queue.next()!.uri;
      expect(firstOfNext, isNot(lastOfCycle));
    });

    test('handles empty and single-track playlists gracefully', () {
      final empty = PlaylistQueue(tracks: const []);
      expect(empty.currentTrack, isNull);
      expect(empty.next(), isNull);
      expect(empty.previous(), isNull);

      final single = PlaylistQueue(tracks: [tracks.first]);
      expect(single.currentTrack?.name, '01_sakura.mp3');
      expect(single.next()?.name, '01_sakura.mp3');
      expect(single.previous()?.name, '01_sakura.mp3');
    });
  });

  group('TimerConfig', () {
    test('returns durations for each phase', () {
      const cfg = TimerConfig(
        focusMinutes: 30,
        shortBreakMinutes: 7,
        longBreakMinutes: 20,
      );
      expect(cfg.durationFor(TimerPhase.focus), const Duration(minutes: 30));
      expect(
        cfg.durationFor(TimerPhase.shortBreak),
        const Duration(minutes: 7),
      );
      expect(
        cfg.durationFor(TimerPhase.longBreak),
        const Duration(minutes: 20),
      );
    });
  });
}
