import 'dart:async';

import 'package:anime_pomodoro/data/repositories/music_repository.dart';
import 'package:anime_pomodoro/data/repositories/progress_repository.dart';
import 'package:anime_pomodoro/data/repositories/settings_repository.dart';
import 'package:anime_pomodoro/data/services/audio_player_service.dart';
import 'package:anime_pomodoro/data/services/notification_service.dart';
import 'package:anime_pomodoro/data/services/prefs_service.dart';
import 'package:anime_pomodoro/data/services/saf_folder_service.dart';
import 'package:anime_pomodoro/domain/models/timer_session.dart';
import 'package:anime_pomodoro/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProgressRepo implements ProgressRepository {
  @override
  Future<List<TimerSession>> getAllSessions() async => [];

  @override
  Future<void> recordSession(TimerSession session) async {}
}

class _FakeSafService extends SafFolderService {
  @override
  Future<SelectedFolder?> pickFolder() async => null;
}

class _FakeAudioService extends AudioPlayerService {
  final _playing = StreamController<bool>.broadcast();
  final _state = StreamController<ProcessingState>.broadcast();

  @override
  Stream<bool> get playingStream => _playing.stream;

  @override
  Stream<ProcessingState> get processingStateStream => _state.stream;

  @override
  Future<void> dispose() async {
    await _playing.close();
    await _state.close();
  }
}

void main() {
  testWidgets('shows Timer and Progress tabs and switches between them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await PrefsService.create();
    final settings = SettingsRepository(prefs);

    await tester.pumpWidget(
      CozyPomodoroApp(
        settingsRepo: settings,
        progressRepo: _FakeProgressRepo(),
        musicRepo: MusicRepository(
          safFolderService: _FakeSafService(),
          settingsRepository: settings,
        ),
        audioService: _FakeAudioService(),
        notificationService: NotificationService(),
        enableWakelock: false,
      ),
    );
    await tester.pump();

    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('Cat Sunset'), findsOneWidget);

    await tester.tap(find.text('Cat Sunset'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Choose Anime Theme'), findsOneWidget);
    expect(find.text('Night Train'), findsOneWidget);
    expect(find.text('Rooftop Sunset'), findsOneWidget);
    await tester.tap(find.text('Night Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Night Train'), findsOneWidget);

    // Toggle Zen mode on and back off
    await tester.tap(find.byTooltip('Zen mode (hide controls)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Tap anywhere to show controls'), findsOneWidget);
    await tester.tap(find.text('Tap anywhere to show controls'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.text('Progress'));
    await tester.pump();
    expect(find.text('Your Progress'), findsOneWidget);
    expect(find.text('No sessions yet'), findsOneWidget);
  });
}
