import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../domain/models/day_summary.dart';
import '../../../../domain/models/pomodoro_theme.dart';

/// Soft rounded 7-day bar chart showing daily focus time with highlighted today pill.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.theme,
    required this.days,
  });

  final PomodoroTheme theme;
  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final maxSeconds = days.fold<int>(
      1800, // minimum 30 min scale so small bars stay readable
      (maxVal, d) => d.totalSeconds > maxVal ? d.totalSeconds : maxVal,
    );
    final dayFmt = DateFormat('E');

    return SizedBox(
      height: 152,
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final ratio = (day.totalSeconds / maxSeconds).clamp(0.0, 1.0);
                final mins = day.totalMinutes;
                final isToday = _isToday(day.date);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          mins > 0 ? _compactLabel(day.totalSeconds) : '',
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          style: TextStyle(
                            color: isToday ? theme.accent : theme.textSecondary,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: mins > 0
                                  ? ratio.clamp(0.10, 1.0)
                                  : 0.05,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: mins > 0
                                      ? LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            theme.accent,
                                            theme.accentSoft,
                                          ],
                                        )
                                      : null,
                                  color: mins > 0
                                      ? null
                                      : theme.textSecondary.withValues(
                                          alpha: 0.16,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 1,
            color: theme.cardBorder.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 6),
          Row(
            children: days.map((day) {
              final isToday = _isToday(day.date);
              return Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isToday
                          ? theme.accent.withValues(alpha: 0.22)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      dayFmt.format(day.date),
                      style: TextStyle(
                        color: isToday ? theme.accent : theme.textSecondary,
                        fontSize: 10.5,
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _compactLabel(int seconds) {
    final totalMin = (seconds / 60).round();
    if (totalMin < 60) return '${totalMin}m';
    final h = totalMin ~/ 60;
    final m = totalMin % 60;
    return m == 0 ? '${h}h' : '${h}h${m}m';
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }
}
