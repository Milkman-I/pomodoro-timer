import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'data/repositories/music_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/audio_player_service.dart';
import 'data/services/database_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/prefs_service.dart';
import 'data/services/saf_folder_service.dart';
import 'ui/features/progress/view_models/progress_view_model.dart';
import 'ui/features/timer/view_models/music_view_model.dart';
import 'ui/features/timer/view_models/timer_view_model.dart';
import 'ui/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final prefsService = await PrefsService.create();
  final databaseService = await DatabaseService.create();
  final notificationService = NotificationService();
  await notificationService.init();

  final settingsRepo = SettingsRepository(prefsService);
  final progressRepo = ProgressRepository(databaseService);
  final musicRepo = MusicRepository(
    safFolderService: SafFolderService(),
    settingsRepository: settingsRepo,
  );
  final audioService = AudioPlayerService();

  runApp(
    CozyPomodoroApp(
      settingsRepo: settingsRepo,
      progressRepo: progressRepo,
      musicRepo: musicRepo,
      audioService: audioService,
      notificationService: notificationService,
    ),
  );
}

class CozyPomodoroApp extends StatefulWidget {
  const CozyPomodoroApp({
    super.key,
    required this.settingsRepo,
    required this.progressRepo,
    required this.musicRepo,
    required this.audioService,
    required this.notificationService,
    this.enableWakelock = true,
  });

  final SettingsRepository settingsRepo;
  final ProgressRepository progressRepo;
  final MusicRepository musicRepo;
  final AudioPlayerService audioService;
  final NotificationService notificationService;
  final bool enableWakelock;

  @override
  State<CozyPomodoroApp> createState() => _CozyPomodoroAppState();
}

class _CozyPomodoroAppState extends State<CozyPomodoroApp> {
  late final ProgressViewModel _progressVm;
  late final MusicViewModel _musicVm;
  late final TimerViewModel _timerVm;

  @override
  void initState() {
    super.initState();
    _progressVm = ProgressViewModel(progressRepository: widget.progressRepo)
      ..loadProgress();
    _musicVm = MusicViewModel(
      musicRepository: widget.musicRepo,
      audioPlayerService: widget.audioService,
    )..restoreFolder();
    _timerVm = TimerViewModel(
      settingsRepository: widget.settingsRepo,
      progressRepository: widget.progressRepo,
      notificationService: widget.notificationService,
      enableWakelock: widget.enableWakelock,
      onSessionRecorded: _progressVm.loadProgress,
      onBreakEntered: _musicVm.pauseIfPlaying,
    );
  }

  @override
  void dispose() {
    _timerVm.dispose();
    _musicVm.dispose();
    _progressVm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProgressViewModel>.value(value: _progressVm),
        ChangeNotifierProvider<MusicViewModel>.value(value: _musicVm),
        ChangeNotifierProvider<TimerViewModel>.value(value: _timerVm),
      ],
      child: MaterialApp(
        title: 'Cozy Pomodoro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFFE88D72),
        ),
        home: const HomeShell(),
      ),
    );
  }
}
