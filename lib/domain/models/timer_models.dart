enum TimerPhase {
  focus('Focus', 'Stay cozy & focused'),
  shortBreak('Short Break', 'Stretch & breathe'),
  longBreak('Long Break', 'Rest your eyes');

  const TimerPhase(this.label, this.hint);

  final String label;
  final String hint;
}

/// User-customizable Pomodoro timer configuration.
class TimerConfig {
  const TimerConfig({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.sessionsBeforeLongBreak = 4,
    this.keepScreenOn = true,
    this.pauseMusicOnBreak = false,
  });

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLongBreak;
  final bool keepScreenOn;
  final bool pauseMusicOnBreak;

  int minutesFor(TimerPhase phase) => switch (phase) {
    TimerPhase.focus => focusMinutes,
    TimerPhase.shortBreak => shortBreakMinutes,
    TimerPhase.longBreak => longBreakMinutes,
  };

  Duration durationFor(TimerPhase phase) => Duration(minutes: minutesFor(phase));

  TimerConfig copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? sessionsBeforeLongBreak,
    bool? keepScreenOn,
    bool? pauseMusicOnBreak,
  }) {
    return TimerConfig(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      sessionsBeforeLongBreak:
          sessionsBeforeLongBreak ?? this.sessionsBeforeLongBreak,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      pauseMusicOnBreak: pauseMusicOnBreak ?? this.pauseMusicOnBreak,
    );
  }
}
