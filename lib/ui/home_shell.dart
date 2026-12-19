import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/animated_theme_background.dart';
import 'core/bottom_nav_bar.dart';
import 'features/progress/view_models/progress_view_model.dart';
import 'features/progress/views/progress_view.dart';
import 'features/timer/view_models/music_view_model.dart';
import 'features/timer/view_models/timer_view_model.dart';
import 'features/timer/views/timer_view.dart';

/// Main 2-tab shell (Timer & Progress only) sharing the live anime background.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<TimerViewModel>().syncNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerViewModel>();
    final music = context.watch<MusicViewModel>();
    final progress = context.watch<ProgressViewModel>();
    final theme = timer.theme;

    return Scaffold(
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedThemeBackground(
            theme: theme,
            extraDim: _selectedIndex == 1,
          ),
          IndexedStack(
            index: _selectedIndex,
            children: [
              TimerView(timer: timer, music: music),
              ProgressView(theme: theme, progress: progress),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: CozyBottomNavBar(
              theme: theme,
              selectedIndex: _selectedIndex,
              onSelected: (index) {
                setState(() => _selectedIndex = index);
                if (index == 1) {
                  progress.loadProgress();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
