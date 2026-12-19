import 'package:flutter/foundation.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/day_summary.dart';
import '../../../../domain/models/timer_session.dart';

class ProgressViewModel extends ChangeNotifier {
  ProgressViewModel({required ProgressRepository progressRepository})
    : _repo = progressRepository;

  final ProgressRepository _repo;

  List<DaySummary> _allDays = const [];
  ProgressFilter _filter = ProgressFilter.all;
  bool _isLoading = false;
  bool _disposed = false;
  int _streakDays = 0;

  ProgressFilter get filter => _filter;
  bool get isLoading => _isLoading;
  int get streakDays => _streakDays;

  int get totalSecondsAllTime =>
      _allDays.fold(0, (sum, d) => sum + d.totalSeconds);

  int get totalSessionsAllTime =>
      _allDays.fold(0, (sum, d) => sum + d.sessionCount);

  int get todaySeconds {
    final todayKey = TimerSession.formatLocalDate(DateTime.now());
    for (final d in _allDays) {
      if (d.dateKey == todayKey) return d.totalSeconds;
    }
    return 0;
  }

  int get todaySessions {
    final todayKey = TimerSession.formatLocalDate(DateTime.now());
    for (final d in _allDays) {
      if (d.dateKey == todayKey) return d.sessionCount;
    }
    return 0;
  }

  List<DaySummary> get filteredDays {
    if (_filter == ProgressFilter.all) return _allDays;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cutoff = _filter == ProgressFilter.week
        ? today.subtract(const Duration(days: 6))
        : today.subtract(const Duration(days: 29));
    return _allDays.where((d) => !d.date.isBefore(cutoff)).toList();
  }

  /// Always returns exactly 7 entries ordered oldest -> today for the bar chart.
  List<DaySummary> get lastSevenDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final byKey = {for (final d in _allDays) d.dateKey: d};

    return List<DaySummary>.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      final key = TimerSession.formatLocalDate(date);
      return byKey[key] ??
          DaySummary(
            dateKey: key,
            date: date,
            totalSeconds: 0,
            sessionCount: 0,
          );
    });
  }

  void setFilter(ProgressFilter newFilter) {
    if (_filter == newFilter) return;
    _filter = newFilter;
    notifyListeners();
  }

  Future<void> loadProgress() async {
    _isLoading = true;
    notifyListeners();
    try {
      final sessions = await _repo.getAllSessions();
      _allDays = ProgressRepository.aggregateByDay(sessions);
      _streakDays = ProgressRepository.calculateStreak(_allDays);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
