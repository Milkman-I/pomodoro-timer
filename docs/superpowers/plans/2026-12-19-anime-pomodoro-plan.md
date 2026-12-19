# Cozy Anime Pomodoro Timer Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter Android Pomodoro timer app with 6 cute anime themes, only Timer and Progress tabs, all-day focus history, and local-folder background music playback (in order or shuffled).

**Architecture:** Layered MVVM (`lib/domain/models/`, `lib/data/{services,repositories}/`, `lib/ui/{core,features}/`). Timer, theme, and music state use `ChangeNotifier` ViewModels injected via `provider`, with SQLite (`sqflite`) for session history, `SharedPreferences` for settings, `just_audio` for playback, and a Kotlin `MethodChannel` for Android SAF folder picking/listing.

**Tech Stack:** Flutter 3.50.1, Dart 3.14.0, `provider`, `sqflite`, `path`, `shared_preferences`, `just_audio`, `audio_session`, `wakelock_plus`, `flutter_local_notifications`, `intl`.

**Spec:** [2026-12-19-anime-pomodoro-design.md](file:///f:/Timer/docs/superpowers/specs/2026-12-19-anime-pomodoro-design.md)

## Global Constraints
- Exactly 2 bottom navigation tabs: **Timer** and **Progress**.
- Exactly 6 themes: `sakura_study`, `rainy_cafe`, `moonlight_room`, `matcha_garden`, `sunset_rooftop`, `snowy_cabin`.
- Music player reads user-chosen folder via Android SAF (`ACTION_OPEN_DOCUMENT_TREE`) with persisted read permissions.
- All data stored locally offline (no network/auth/ads).
- Zero errors/warnings in `dart analyze`.

## Review Focus
- Timer accuracy when minimized: compute remaining seconds from `targetEndTime` rather than decrementing a counter.
- Empty or revoked SAF folder URI on restart: gracefully show "Select music folder" instead of crashing.
- Audio file sorting & shuffle: natural case-insensitive order; shuffle never repeats a track until all tracks in the cycle have played.
- Progress streak edge case: a streak counts consecutive local calendar days ending today OR yesterday (if the user hasn't finished today's session yet, yesterday's streak is still intact).
- Long track filenames in mini-player bar: ellipsis overflow so UI never triggers `RenderFlex overflowed`.

---

### Task 1: Scaffold Flutter Project & Generate 6 Cute Anime Backgrounds
**Files:**
- Create: Flutter Android project in `f:\Timer`
- Create: `assets/backgrounds/{sakura_study,rainy_cafe,moonlight_room,matcha_garden,sunset_rooftop,snowy_cabin}.png`
- Modify: `pubspec.yaml`

- [ ] **Step 1:** Run `flutter create --platforms=android --org=net.pomodor.anime .` inside `f:\Timer` (preserving `docs/`).
- [ ] **Step 2:** Generate 6 cohesive portrait (9:16) cute anime/lo-fi background illustrations using `image-generator` subagent into `assets/backgrounds/`.
- [ ] **Step 3:** Add dependencies (`provider`, `sqflite`, `path`, `shared_preferences`, `just_audio`, `audio_session`, `wakelock_plus`, `flutter_local_notifications`, `intl`) and register `assets/backgrounds/` in `pubspec.yaml`.
- [ ] **Step 4:** Run `flutter pub get` and verify exit code 0.

### Task 2: Domain Models & 6-Theme Registry
**Files:**
- Create: `lib/domain/models/pomodoro_theme.dart`
- Create: `lib/domain/models/timer_models.dart`
- Create: `lib/domain/models/timer_session.dart`
- Create: `lib/domain/models/day_summary.dart`
- Create: `lib/domain/models/music_models.dart`
- Create: `lib/ui/core/theme_registry.dart`
- Test: `test/domain/models_test.dart`

- [ ] **Step 1:** Define immutable domain models (`PomodoroTheme`, `TimerPhase`, `TimerConfig`, `TimerSession`, `DaySummary`, `MusicTrack`, `MusicPlayMode`, `PlaylistQueue`).
- [ ] **Step 2:** Implement `ThemeRegistry.themes` with all 6 cute anime themes, colors, glass tints, and background asset paths.
- [ ] **Step 3:** Implement `PlaylistQueue` supporting **in-order loop** and **shuffle without repeat** plus `next()` / `previous()`.
- [ ] **Step 4:** Write and run unit tests for `PlaylistQueue` (order loop, shuffle no-repeat, single-track, empty list) and `TimerConfig`.

### Task 3: Data Services & Repositories
**Files:**
- Create: `lib/data/services/prefs_service.dart`
- Create: `lib/data/services/database_service.dart`
- Create: `lib/data/services/saf_folder_service.dart`
- Create: `lib/data/services/audio_player_service.dart`
- Create: `lib/data/services/notification_service.dart`
- Create: `lib/data/repositories/settings_repository.dart`
- Create: `lib/data/repositories/progress_repository.dart`
- Create: `lib/data/repositories/music_repository.dart`
- Modify: `android/app/src/main/kotlin/.../MainActivity.kt`
- Modify: `android/app/src/main/AndroidManifest.xml`
- Test: `test/data/progress_aggregation_test.dart`

- [ ] **Step 1:** Implement `MainActivity.kt` `MethodChannel("net.pomodor.anime/saf_folder")` handling `pickFolder` (`ACTION_OPEN_DOCUMENT_TREE` + `takePersistableUriPermission`) and `listAudioFiles(treeUri)`.
- [ ] **Step 2:** Update `AndroidManifest.xml` with `WAKE_LOCK`, `POST_NOTIFICATIONS`, and `FOREGROUND_SERVICE` / `FOREGROUND_SERVICE_MEDIA_PLAYBACK` permissions where needed.
- [ ] **Step 3:** Implement `PrefsService`, `DatabaseService` (`sessions` table indexed by `local_date`), `SafFolderService`, `AudioPlayerService` (`just_audio` + `audio_session`), and `NotificationService`.
- [ ] **Step 4:** Implement `SettingsRepository`, `ProgressRepository` (including `aggregateByDay()` and `calculateStreak()`), and `MusicRepository`.
- [ ] **Step 5:** Write and run unit tests for daily aggregation and streak calculation (including today-missing-but-yesterday-active edge case).

### Task 4: ViewModels (Timer, Progress, Music, Theme)
**Files:**
- Create: `lib/ui/features/timer/view_models/timer_view_model.dart`
- Create: `lib/ui/features/timer/view_models/music_view_model.dart`
- Create: `lib/ui/features/progress/view_models/progress_view_model.dart`
- Test: `test/ui/timer_view_model_test.dart`

- [ ] **Step 1:** Implement `TimerViewModel` with `targetEndTime`-based ticking, Start/Pause/Reset/Skip, auto-transition (every 4th Focus -> Long Break), session logging, wakelock sync, and notification trigger.
- [ ] **Step 2:** Implement `MusicViewModel` wrapping `MusicRepository` & `AudioPlayerService` (pick folder, restore saved folder safely, play/pause, prev/next, toggle in-order/shuffled, volume control).
- [ ] **Step 3:** Implement `ProgressViewModel` loading summary stats (today, streak, total), 7-day chart series, and filterable day-by-day history (`Week` / `Month` / `All`).
- [ ] **Step 4:** Write and run unit tests for `TimerViewModel` phase transitions and countdown behavior.

### Task 5: Cozy Anime UI (Shared Components, Timer Tab, Progress Tab, App Wiring)
**Files:**
- Create: `lib/ui/core/glass_card.dart`
- Create: `lib/ui/core/bottom_nav_bar.dart`
- Create: `lib/ui/features/timer/views/timer_view.dart`
- Create: `lib/ui/features/timer/views/theme_picker_sheet.dart`
- Create: `lib/ui/features/timer/views/timer_settings_dialog.dart`
- Create: `lib/ui/features/timer/views/music_player_bar.dart`
- Create: `lib/ui/features/progress/views/weekly_bar_chart.dart`
- Create: `lib/ui/features/progress/views/day_history_tile.dart`
- Create: `lib/ui/features/progress/views/progress_view.dart`
- Create: `lib/ui/home_shell.dart`
- Modify: `lib/main.dart`
- Test: `test/widget_test.dart`

- [ ] **Step 1:** Build `GlassCard` (translucent frosted surface adapting to theme) and the 2-tab `CozyBottomNavBar` (`Timer` and `Progress`).
- [ ] **Step 2:** Build `TimerView` with full-bleed animated theme background, top icon bar (theme, music sheet, timer settings), glowing circular countdown ring, phase selector pills, playback buttons, and compact `MusicPlayerBar` (with ellipsis track title overflow guard).
- [ ] **Step 3:** Build `ThemePickerSheet` (2x3 visual grid of the 6 anime backgrounds) and `TimerSettingsDialog`.
- [ ] **Step 4:** Build `ProgressView` with summary cards (Today / Streak / All-Time), `Week / Month / All` filter chips, `WeeklyBarChart` (`CustomPainter`), scrollable `DayHistoryTile` list, and cozy empty state.
- [ ] **Step 5:** Wire `MultiProvider` and `HomeShell` in `lib/main.dart`, keeping the active theme background smooth across both tabs.
- [ ] **Step 6:** Write widget tests confirming 2 tabs exist, timer renders `25:00`, theme picker displays all 6 themes, and Progress tab renders summary + history.

### Task 6: Verification
- [ ] **Step 1:** Run `dart analyze` and fix any issues until clean.
- [ ] **Step 2:** Run `flutter test` and confirm all unit + widget tests pass.
- [ ] **Step 3:** Run `flutter build apk --debug` (if Android SDK is configured) to verify native Kotlin `MethodChannel` and Gradle manifest compile cleanly.
