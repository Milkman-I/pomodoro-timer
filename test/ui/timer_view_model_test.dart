import 'package:anime_pomodoro/data/repositories/progress_repository.dart';
import 'package:anime_pomodoro/data/repositories/settings_repository.dart';
import 'package:anime_pomodoro/data/services/notification_service.dart';
import 'package:anime_pomodoro/data/services/prefs_service.dart';
import 'package:anime_pomodoro/domain/models/timer_models.dart';
import 'package:anime_pomodoro/domain/models/timer_session.dart';
import 'package:anime_pomodoro/ui/features/timer/view_models/timer_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProgressRepository implements ProgressRepository {
  final List<TimerSession> saved = [];

  @override
  Future<List<TimerSession>> getAllSessions() async => saved;

  @override
  Future<void> recordSession(TimerSession session) async {
    saved.add(session);
  }
}

void main() {
  test('TimerViewModel formats initial focus time and skips phases', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PrefsService.create();
    final settings = SettingsRepository(prefs);
    final vm = TimerViewModel(
      settingsRepository: settings,
      progressRepository: _FakeProgressRepository(),
      notificationService: NotificationService(),
      enableWakelock: false,
    );

    expect(vm.phase, TimerPhase.focus);
    expect(vm.formattedTime, '25:00');
    expect(vm.isRunning, isFalse);

    vm.skip();
    expect(vm.phase, TimerPhase.shortBreak);
    expect(vm.formattedTime, '05:00');

    vm.skip();
    expect(vm.phase, TimerPhase.focus);
    expect(vm.formattedTime, '25:00');

    await vm.setTheme('night_train');
    expect(vm.theme.id, 'night_train');

    vm.dispose();
  });
}
