import 'package:intl/intl.dart';

/// A single completed focus session persisted in SQLite.
class TimerSession {
  const TimerSession({
    this.id,
    required this.startedAt,
    required this.completedAt,
    required this.durationSeconds,
    required this.localDate,
    required this.themeId,
  });

  final int? id;
  final DateTime startedAt;
  final DateTime completedAt;
  final int durationSeconds;

  /// Calendar date in `yyyy-MM-dd` format (local time) for fast day grouping.
  final String localDate;
  final String themeId;

  static String formatLocalDate(DateTime dt) =>
      DateFormat('yyyy-MM-dd').format(dt);

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'started_at': startedAt.millisecondsSinceEpoch,
    'completed_at': completedAt.millisecondsSinceEpoch,
    'duration_seconds': durationSeconds,
    'local_date': localDate,
    'theme_id': themeId,
  };

  factory TimerSession.fromMap(Map<String, Object?> map) => TimerSession(
    id: map['id'] as int?,
    startedAt: DateTime.fromMillisecondsSinceEpoch(map['started_at'] as int),
    completedAt: DateTime.fromMillisecondsSinceEpoch(
      map['completed_at'] as int,
    ),
    durationSeconds: map['duration_seconds'] as int,
    localDate: map['local_date'] as String,
    themeId: map['theme_id'] as String,
  );
}
