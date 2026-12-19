import 'package:flutter/material.dart';

import '../../../../domain/models/pomodoro_theme.dart';
import '../../../../domain/models/timer_models.dart';

Future<TimerConfig?> showTimerSettingsDialog(
  BuildContext context, {
  required PomodoroTheme theme,
  required TimerConfig current,
}) {
  return showDialog<TimerConfig>(
    context: context,
    builder: (ctx) => _TimerSettingsDialog(theme: theme, current: current),
  );
}

class _TimerSettingsDialog extends StatefulWidget {
  const _TimerSettingsDialog({required this.theme, required this.current});

  final PomodoroTheme theme;
  final TimerConfig current;

  @override
  State<_TimerSettingsDialog> createState() => _TimerSettingsDialogState();
}

class _TimerSettingsDialogState extends State<_TimerSettingsDialog> {
  late int _focus;
  late int _shortBreak;
  late int _longBreak;
  late bool _keepScreenOn;
  late bool _pauseMusicOnBreak;

  @override
  void initState() {
    super.initState();
    _focus = widget.current.focusMinutes;
    _shortBreak = widget.current.shortBreakMinutes;
    _longBreak = widget.current.longBreakMinutes;
    _keepScreenOn = widget.current.keepScreenOn;
    _pauseMusicOnBreak = widget.current.pauseMusicOnBreak;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Timer Settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DurationSlider(
              label: 'Focus',
              value: _focus,
              min: 5,
              max: 90,
              accent: t.accent,
              onChanged: (v) => setState(() => _focus = v),
            ),
            _DurationSlider(
              label: 'Short Break',
              value: _shortBreak,
              min: 1,
              max: 30,
              accent: t.accent,
              onChanged: (v) => setState(() => _shortBreak = v),
            ),
            _DurationSlider(
              label: 'Long Break',
              value: _longBreak,
              min: 5,
              max: 45,
              accent: t.accent,
              onChanged: (v) => setState(() => _longBreak = v),
            ),
            const Divider(),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Keep screen awake'),
              value: _keepScreenOn,
              activeThumbColor: t.accent,
              onChanged: (v) => setState(() => _keepScreenOn = v),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Pause music during breaks'),
              value: _pauseMusicOnBreak,
              activeThumbColor: t.accent,
              onChanged: (v) => setState(() => _pauseMusicOnBreak = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: t.accent),
          onPressed: () {
            Navigator.of(context).pop(
              widget.current.copyWith(
                focusMinutes: _focus,
                shortBreakMinutes: _shortBreak,
                longBreakMinutes: _longBreak,
                keepScreenOn: _keepScreenOn,
                pauseMusicOnBreak: _pauseMusicOnBreak,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _DurationSlider extends StatelessWidget {
  const _DurationSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.accent,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final Color accent;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              '$value min',
              style: TextStyle(color: accent, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          activeColor: accent,
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}
