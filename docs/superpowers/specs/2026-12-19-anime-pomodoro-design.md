# Cozy Anime Pomodoro Timer — Design Spec

**Date:** 2026-12-19  
**Platform:** Android (Flutter 3.50.1 / Dart 3.14.0)  
**Reference:** `net.devfloor.pomodor` (*My Little Pomodoro: Focus Time*)

## Intent & Goals
Build a minimal, cozy, anime/lo-fi styled Android Pomodoro timer inspired by *My Little Pomodoro*, stripped down to only what the user wants:
1. **Only 2 tabs:** **Timer** and **Progress** (all-day historical focus tracking).
2. **6 cute anime themes**, each with its own full-screen cohesive anime/lo-fi background image and matching translucent glass UI color palette.
3. **Local folder background music player** that lets the user select a folder on their Android device and play audio files **in order** or **shuffled**.

## Non-Goals
- No room decoration, furniture store, currency, avatar customization, exercise modes, social features, login/cloud sync, ads, or app blocking.
- No third tab or separate settings/music screen (accessed via compact icons/sheets inside the Timer tab).

## Constraints
- Android-first (minSdk 23+, targetSdk latest supported by Flutter 3.50.1).
- Offline-first: all timer history, theme choice, durations, and music preferences persist locally on device.
- Modern Android Scoped Storage safe: use Android Storage Access Framework (`ACTION_OPEN_DOCUMENT_TREE`) with persisted read permissions (`takePersistableUriPermission`) instead of invasive all-files storage permissions.
- Original cohesive anime/lo-fi background assets stored locally under `assets/backgrounds/` (zero copyrighted/watermarked web rips).

## Approaches Considered
1. **Flutter (Android) — Chosen:** Fast iteration, smooth animations and frosted-glass styling, easy custom charts, and future cross-platform portability.
2. **Native Kotlin + Jetpack Compose:** Smaller APK and direct Android APIs, but more boilerplate for custom anime UI effects and charts.

## Architecture (MVVM + Layered Data/Domain/UI)
```text
lib/
├── data/
│   ├── repositories/
│   │   ├── music_repository.dart
│   │   ├── progress_repository.dart
│   │   └── settings_repository.dart
│   └── services/
│       ├── audio_player_service.dart
│       ├── database_service.dart
│       ├── notification_service.dart
│       ├── prefs_service.dart
│       └── saf_folder_service.dart
├── domain/
│   └── models/
│       ├── day_summary.dart
│       ├── music_models.dart
│       ├── pomodoro_theme.dart
│       ├── timer_models.dart
│       └── timer_session.dart
└── ui/
    ├── core/
    │   ├── glass_card.dart
    │   ├── theme_registry.dart
    │   └── bottom_nav_bar.dart
    └── features/
        ├── progress/
        │   ├── view_models/progress_view_model.dart
        │   └── views/
        │       ├── day_history_tile.dart
        │       ├── progress_view.dart
        │       └── weekly_bar_chart.dart
        └── timer/
            ├── view_models/timer_view_model.dart
            └── views/
                ├── music_player_bar.dart
                ├── theme_picker_sheet.dart
                ├── timer_settings_dialog.dart
                └── timer_view.dart
```

## The 6 Cute Anime Themes
| ID | Name | Visual Vibe | Accent Palette |
|---|---|---|---|
| `sakura_study` | Sakura Study | Soft pink desk by cherry-blossom window | Blossom pink / warm cream |
| `rainy_cafe` | Rainy Café | Cozy amber window, coffee cup, raindrops | Warm amber / espresso |
| `moonlight_room` | Moonlight Room | Deep indigo bedroom, starry sky, desk lamp | Lavender / midnight blue |
| `matcha_garden` | Matcha Garden | Mint & sage sunlit veranda overlooking garden | Matcha green / soft cream |
| `sunset_rooftop` | Sunset Rooftop | Peach/coral golden-hour clouds over town | Coral peach / dusky rose |
| `snowy_cabin` | Snowy Cabin | Pastel icy blue window, snowfall, fairy lights | Frost blue / warm gold |

## Feature Details

### 1. Timer Tab
- Full-bleed background image for the active theme with a subtle scrim for legibility.
- Top action icons: **Theme Palette** (opens 6-theme visual picker bottom sheet), **Music** (toggles/expands music player controls), **Timer Settings** (custom Focus / Short Break / Long Break minutes, keep-screen-on toggle, pause-music-on-break toggle).
- Centered translucent glass card with animated circular countdown ring, phase pill (`Focus` / `Short Break` / `Long Break`), large tabular countdown digits (`MM:SS`), session counter (`Session 1`), Start/Pause primary button, Reset, and Skip.
- Accurate timing via `targetEndTime` (`DateTime`) so backgrounding or screen lock never drifts the timer.
- On Focus completion: persist completed `TimerSession` to SQLite, trigger local notification, advance phase (every 4th focus -> Long Break, otherwise Short Break).

### 2. Local Folder Music Player (Inside Timer Tab)
- Native Kotlin `MethodChannel` (`net.pomodor.anime/saf_folder`) using `ACTION_OPEN_DOCUMENT_TREE`:
  - `pickFolder` -> returns `{uri, displayName}` and persists read permission.
  - `listAudioFiles(treeUri)` -> scans immediate audio files (`.mp3`, `.m4a`, `.wav`, `.ogg`, `.flac`, `.aac`) and returns sorted `{name, uri}` entries.
- Playback via `just_audio` playing `content://` URIs directly, with background audio focus & notification-friendly session configuration.
- Play modes:
  - **In Order:** sequential loop (`0 -> 1 -> ... -> n-1 -> 0`).
  - **Shuffled:** Fisher-Yates shuffled order without immediate repeats; cycles smoothly when exhausted.
- Compact translucent bottom mini-bar on the Timer tab (track name, Prev, Play/Pause, Next, Order/Shuffle toggle) plus an expandable sheet with **Change Folder**, **Volume slider**, and track list preview.
- Persists folder URI, folder name, play mode, and volume in `SharedPreferences`.

### 3. Progress Tab
- Same active anime theme background with a slightly deeper translucent overlay for easy reading.
- Summary stat cards: **Today** (focus duration), **Current Streak** (consecutive days with >= 1 completed focus session), **All-Time Total** (total focus hours + sessions).
- Filter chips: **Week** / **Month** / **All** (default `All` for history list; chart shows last 7 days or selected window).
- **7-day Bar Chart** rendered cleanly with `CustomPainter` (soft theme-accented rounded bars with day labels and durations).
- **Day-by-Day History List:** Scrollable list grouped by local date (`Today`, `Yesterday`, or formatted date) showing total focus minutes and completed session count per day.
- Empty state with cozy anime-themed message when no sessions exist yet.

## Verification Strategy
- **Unit tests:** Timer phase transitions, `targetEndTime` remaining calculation, playlist ordering & shuffle (no repeat before cycle finishes), streak & daily grouping aggregation logic.
- **Widget tests:** Timer tab rendering & switching phases, theme picker selection updating active theme, Progress tab displaying summary stats and day history.
- **Static analysis:** `dart analyze` with zero errors/warnings.
- **Android build check:** Verify APK compiles cleanly (if Android SDK is available).
