import '../../domain/models/day_summary.dart';
import '../../domain/models/timer_session.dart';
import '../services/database_service.dart';

/// Stores and aggregates completed focus sessions across all days.
class ProgressRepository {
  ProgressRepository(this._db);

  final DatabaseService _db;

  Future<void> recordSession(TimerSession session) => _db.insertSession(session);

  Future<List<TimerSession>> getAllSessions() => _db.getAllSessions();

  /// Groups sessions by local calendar day (`yyyy-MM-dd`), newest day first.
  static List<DaySummary> aggregateByDay(List<TimerSession> sessions) {
    final map = <String, ({DateTime date, int seconds, int count})>{};

    for (final s in sessions) {
      final existing = map[s.localDate];
      if (existing == null) {
        final localDay = DateTime(
          s.completedAt.year,
          s.completedAt.month,
          s.completedAt.day,
        );
        map[s.localDate] = (
          date: localDay,
          seconds: s.durationSeconds,
          count: 1,
        );
      } else {
        map[s.localDate] = (
          date: existing.date,
          seconds: existing.seconds + s.durationSeconds,
          count: existing.count + 1,
        );
      }
    }

    final summaries = map.entries
        .map(
          (e) => DaySummary(
            dateKey: e.key,
            date: e.value.date,
            totalSeconds: e.value.seconds,
            sessionCount: e.value.count,
          ),
        )
        .toList();

    summaries.sort((a, b) => b.date.compareTo(a.date));
    return summaries;
  }

  /// Calculates consecutive days with >= 1 completed focus session ending
  /// today, or ending yesterday if today has no completed sessions yet.
  static int calculateStreak(List<DaySummary> summaries, {DateTime? now}) {
    if (summaries.isEmpty) return 0;
    final activeDates = summaries
        .where((d) => d.sessionCount > 0)
        .map((d) => d.dateKey)
        .toSet();
    if (activeDates.isEmpty) return 0;

    final ref = now ?? DateTime.now();
    var cursor = DateTime(ref.year, ref.month, ref.day);
    if (!activeDates.contains(TimerSession.formatLocalDate(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!activeDates.contains(TimerSession.formatLocalDate(cursor))) {
        return 0;
      }
    }

    var streak = 0;
    while (activeDates.contains(TimerSession.formatLocalDate(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
