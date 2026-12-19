/// Aggregated focus progress for one local calendar day.
class DaySummary {
  const DaySummary({
    required this.dateKey,
    required this.date,
    required this.totalSeconds,
    required this.sessionCount,
  });

  final String dateKey;
  final DateTime date;
  final int totalSeconds;
  final int sessionCount;

  int get totalMinutes => (totalSeconds / 60).round();
}

enum ProgressFilter {
  week('Week'),
  month('Month'),
  all('All');

  const ProgressFilter(this.label);

  final String label;
}
