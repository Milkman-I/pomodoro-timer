import 'package:flutter/material.dart';

import '../../../../domain/models/day_summary.dart';
import '../../../../domain/models/pomodoro_theme.dart';
import '../../../core/glass_card.dart';
import '../view_models/progress_view_model.dart';
import 'day_history_tile.dart';
import 'weekly_bar_chart.dart';

/// Landscape 2-column Progress tab: stats + 7-day chart on the left,
/// filterable all-day history list on the right.
class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.theme,
    required this.progress,
  });

  final PomodoroTheme theme;
  final ProgressViewModel progress;

  @override
  Widget build(BuildContext context) {
    final filtered = progress.filteredDays;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 74),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column: header, 3 summary cards, 7-day bar chart
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Progress',
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Every cozy session counts across all days.',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            theme: theme,
                            label: 'Today',
                            value: DayHistoryTile.formatDurationShort(
                              progress.todaySeconds,
                            ),
                            sub: '${progress.todaySessions} done',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            theme: theme,
                            label: 'Streak',
                            value: '${progress.streakDays}d',
                            sub: 'in a row',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            theme: theme,
                            label: 'All Time',
                            value: DayHistoryTile.formatDurationShort(
                              progress.totalSecondsAllTime,
                            ),
                            sub: '${progress.totalSessionsAllTime} done',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      theme: theme,
                      borderRadius: 22,
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Last 7 Days',
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          WeeklyBarChart(
                            theme: theme,
                            days: progress.lastSevenDays,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 18),
            // Right column: filter chips + scrollable day-by-day history
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Daily History',
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      ...ProgressFilter.values.map((f) {
                        final selected = progress.filter == f;
                        return ChoiceChip(
                          label: Text(f.label),
                          selected: selected,
                          onSelected: (_) => progress.setFilter(f),
                          selectedColor: theme.accent.withValues(alpha: 0.30),
                          labelStyle: TextStyle(
                            color: selected
                                ? theme.textPrimary
                                : theme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          visualDensity: VisualDensity.compact,
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: progress.loadProgress,
                      color: theme.accent,
                      child: progress.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : filtered.isEmpty
                              ? ListView(
                                  children: [
                                    GlassCard(
                                      theme: theme,
                                      borderRadius: 22,
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.auto_awesome_rounded,
                                            color: theme.accent,
                                            size: 32,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'No sessions yet',
                                            style: TextStyle(
                                              color: theme.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Complete your first focus session in the Timer tab to see it logged here.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: theme.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) =>
                                      DayHistoryTile(
                                        theme: theme,
                                        summary: filtered[index],
                                      ),
                                ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.theme,
    required this.label,
    required this.value,
    required this.sub,
  });

  final PomodoroTheme theme;
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      theme: theme,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            sub,
            style: TextStyle(
              color: theme.accent,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
