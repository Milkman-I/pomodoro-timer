import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../data/services/notification_service.dart';
import '../../../../domain/models/pomodoro_theme.dart';
import '../../../../domain/models/timer_models.dart';
import '../../../../domain/models/timer_session.dart';
import '../../../core/theme_registry.dart';

/// Holds Pomodoro countdown, active anime theme, and session completion logic.
class TimerViewModel extends ChangeNotifier {
  TimerViewModel({
    required SettingsRepository settingsRepository,
    required ProgressRepository progressRepository,
    required NotificationService notificationService,
    this.onSessionRecorded,
    this.onBreakEntered,
    this.onFocusEntered,
    this.enableWakelock = true,
  }) : _settings = settingsRepository,
       _progress = progressRepository,
       _notifications = notificationService {
    _config = _settings.loadTimerConfig();
    _theme = ThemeRegistry.byId(_settings.loadThemeId());
    _remainingSeconds = _config.durationFor(_phase).inSeconds;
  }

  final SettingsRepository _settings;
  final ProgressRepository _progress;
  final NotificationService _notifications;
  final VoidCallback? onSessionRecorded;
  final VoidCallback? onBreakEntered;
  final VoidCallback? onFocusEntered;
  final bool enableWakelock;

  late TimerConfig _config;
  late PomodoroTheme _theme;
  TimerPhase _phase = TimerPhase.focus;
  bool _isRunning = false;
  bool _disposed = false;
  int _completedFocusInCycle = 0;
  int _remainingSeconds = 25 * 60;
  DateTime? _targetEndTime;
  DateTime? _sessionStartedAt;
  Timer? _ticker;

  TimerConfig get config => _config;
  PomodoroTheme get theme => _theme;
  TimerPhase get phase => _phase;
  bool get isRunning => _isRunning;
  int get completedFocusInCycle => _completedFocusInCycle;
  int get currentSessionNumber => _completedFocusInCycle + 1;
  int get remainingSeconds => _remainingSeconds;
  int get totalPhaseSeconds => _config.durationFor(_phase).inSeconds;

  double get progress {
    final total = totalPhaseSeconds;
    if (total <= 0) return 0;
    return (1 - (_remainingSeconds / total)).clamp(0.0, 1.0);
  }

  String get formattedTime {
    final mins = _remainingSeconds ~/ 60;
    final secs = _remainingSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> setTheme(String themeId) async {
    _theme = ThemeRegistry.byId(themeId);
    notifyListeners();
    await _settings.saveThemeId(_theme.id);
  }

  Future<void> updateConfig(TimerConfig newConfig) async {
    _config = newConfig;
    await _settings.saveTimerConfig(newConfig);
    if (!_isRunning) {
      _remainingSeconds = _config.durationFor(_phase).inSeconds;
    }
    _syncWakelock();
    notifyListeners();
  }

  void selectPhase(TimerPhase newPhase) {
    if (_phase == newPhase && !_isRunning) return;
    _pauseInternal();
    _phase = newPhase;
    _remainingSeconds = _config.durationFor(newPhase).inSeconds;
    _sessionStartedAt = null;
    if (newPhase == TimerPhase.focus) {
      onFocusEntered?.call();
    } else if (_config.pauseMusicOnBreak) {
      onBreakEntered?.call();
    }
    notifyListeners();
  }

  void toggleStartPause() {
    if (_isRunning) {
      pause();
    } else {
      start();
    }
  }

  void start() {
    if (_isRunning) return;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = _config.durationFor(_phase).inSeconds;
    }
    _isRunning = true;
    _sessionStartedAt ??= DateTime.now();
    _targetEndTime = DateTime.now().add(Duration(seconds: _remainingSeconds));
    _syncWakelock();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    if (!_isRunning) return;
    _tick();
    _pauseInternal();
    notifyListeners();
  }

  void reset() {
    _pauseInternal();
    _remainingSeconds = _config.durationFor(_phase).inSeconds;
    _sessionStartedAt = null;
    notifyListeners();
  }

  void skip() {
    _pauseInternal();
    _advancePhase(recordFocus: false);
    notifyListeners();
  }

  /// Syncs remaining time immediately (e.g. when returning from background).
  void syncNow() {
    if (_isRunning) _tick();
  }

  void _tick() {
    final target = _targetEndTime;
    if (!_isRunning || target == null) return;

    final diffMs = target.difference(DateTime.now()).inMilliseconds;
    if (diffMs <= 0) {
      _remainingSeconds = 0;
      _onPhaseComplete();
      return;
    }

    final nextSec = (diffMs / 1000).ceil();
    if (nextSec != _remainingSeconds) {
      _remainingSeconds = nextSec;
      notifyListeners();
    }
  }

  Future<void> _onPhaseComplete() async {
    final finishedPhase = _phase;
    final startedAt =
        _sessionStartedAt ??
        DateTime.now().subtract(_config.durationFor(finishedPhase));
    final completedAt = DateTime.now();
    final durationSeconds = _config.durationFor(finishedPhase).inSeconds;

    _pauseInternal();

    if (finishedPhase == TimerPhase.focus) {
      final session = TimerSession(
        startedAt: startedAt,
        completedAt: completedAt,
        durationSeconds: durationSeconds,
        localDate: TimerSession.formatLocalDate(completedAt),
        themeId: _theme.id,
      );
      await _progress.recordSession(session);
      onSessionRecorded?.call();
      await _notifications.showPhaseComplete(
        title: 'Focus session complete!',
        body: 'Great job! Time for a cozy break.',
      );
    } else {
      await _notifications.showPhaseComplete(
        title: 'Break finished!',
        body: 'Ready for your next cozy focus session?',
      );
    }

    _advancePhase(recordFocus: finishedPhase == TimerPhase.focus);
    notifyListeners();
  }

  void _advancePhase({required bool recordFocus}) {
    _sessionStartedAt = null;
    if (_phase == TimerPhase.focus) {
      if (recordFocus) {
        _completedFocusInCycle++;
      }
      if (_completedFocusInCycle > 0 &&
          _completedFocusInCycle % _config.sessionsBeforeLongBreak == 0) {
        _phase = TimerPhase.longBreak;
        _completedFocusInCycle = 0;
      } else {
        _phase = TimerPhase.shortBreak;
      }
      if (_config.pauseMusicOnBreak) {
        onBreakEntered?.call();
      }
    } else {
      _phase = TimerPhase.focus;
      onFocusEntered?.call();
    }
    _remainingSeconds = _config.durationFor(_phase).inSeconds;
  }

  void _pauseInternal() {
    _isRunning = false;
    _targetEndTime = null;
    _ticker?.cancel();
    _ticker = null;
    _syncWakelock();
  }

  void _syncWakelock() {
    if (!enableWakelock) return;
    try {
      if (_isRunning && _config.keepScreenOn) {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
    } catch (_) {
      // Ignored in tests or platforms without wakelock support.
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    if (enableWakelock) {
      try {
        WakelockPlus.disable();
      } catch (_) {}
    }
    super.dispose();
  }
}
