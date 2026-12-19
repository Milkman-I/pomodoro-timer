import 'package:anime_pomodoro/data/repositories/progress_repository.dart';
import 'package:anime_pomodoro/domain/models/timer_session.dart';
import 'package:flutter_test/flutter_test.dart';

TimerSession _session(DateTime day, int seconds) {
  final start = DateTime(day.year, day.month, day.day, 10);
  final end = start.add(Duration(seconds: seconds));
  return TimerSession(
    startedAt: start,
    completedAt: end,
    durationSeconds: seconds,
    localDate: TimerSession.formatLocalDate(end),
    themeId: 'sakura_study',
  );
}

void main() {
  test('aggregates multiple sessions on the same day newest first', () {
    final sessions = [
      _session(DateTime(2026, 12, 17), 1500),
      _session(DateTime(2026, 12, 19), 1500),
      _session(DateTime(2026, 12, 19), 900),
    ];

    final days = ProgressRepository.aggregateByDay(sessions);
    expect(days.length, 2);
    expect(days[0].dateKey, '2026-12-19');
    expect(days[0].sessionCount, 2);
    expect(days[0].totalSeconds, 2400);
    expect(days[1].dateKey, '2026-12-17');
    expect(days[1].sessionCount, 1);
  });

  test('streak counts consecutive days ending today', () {
    final days = ProgressRepository.aggregateByDay([
      _session(DateTime(2026, 12, 19), 1500),
      _session(DateTime(2026, 12, 18), 1500),
      _session(DateTime(2026, 12, 17), 1500),
      _session(DateTime(2026, 12, 15), 1500),
    ]);

    final streak = ProgressRepository.calculateStreak(
      days,
      now: DateTime(2026, 12, 19, 15),
    );
    expect(streak, 3);
  });

  test('streak stays alive if yesterday was active but today is empty', () {
    final days = ProgressRepository.aggregateByDay([
      _session(DateTime(2026, 12, 18), 1500),
      _session(DateTime(2026, 12, 17), 1500),
    ]);

    final streak = ProgressRepository.calculateStreak(
      days,
      now: DateTime(2026, 12, 19, 9),
    );
    expect(streak, 2);
  });

  test('streak resets to 0 when both today and yesterday are empty', () {
    final days = ProgressRepository.aggregateByDay([
      _session(DateTime(2026, 12, 16), 1500),
    ]);

    final streak = ProgressRepository.calculateStreak(
      days,
      now: DateTime(2026, 12, 19, 9),
    );
    expect(streak, 0);
  });
}
