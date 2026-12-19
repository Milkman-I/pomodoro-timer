<div align="center">

<img src="assets/app_icon.png" alt="Cozy Pomodoro Logo" width="112" height="112" />

# Cozy Pomodoro

**A calm, landscape-only anime Pomodoro timer for Android with 6 looping video themes, local folder music playback, and all-day progress tracking.**

[![Build & Release APK](https://github.com/Milkman-I/pomodoro-timer/actions/workflows/build-apk.yml/badge.svg)](https://github.com/Milkman-I/pomodoro-timer/actions/workflows/build-apk.yml)
[![Latest Release](https://img.shields.io/github/v/release/Milkman-I/pomodoro-timer?label=latest%20apk)](https://github.com/Milkman-I/pomodoro-timer/releases/latest)
![Platform](https://img.shields.io/badge/platform-Android%20(Landscape)-E88D72)
![Flutter](https://img.shields.io/badge/Flutter-3.x-54C5F8)

</div>

---

## Features

- **Landscape-Only Full-Screen Design** — Built specifically for cozy 16:9 anime video backgrounds with immersive sticky full-screen mode and a floating 2-tab bar (**Timer** & **Progress**).
- **6 Animated Looping Video Themes** — Crisp, muted 720p H.264 looping videos (`5.66 MB` total) with matching frosted-glass color palettes and instant poster thumbnails.
- **Zen Focus Mode** — One tap hides all controls so only a clean floating clock sits over the animated scene. Tap anywhere to bring controls back.
- **Session Cycle Dots & Breathing Glow** — Visual 4-dot indicator toward your next Long Break, gentle pulsing countdown ring while running, tactile haptics, and `targetEndTime`-based ticking so backgrounding never drifts.
- **Local Folder Background Music** — Pick any folder on your Android device via Storage Access Framework (`ACTION_OPEN_DOCUMENT_TREE`) with persisted permissions. Play audio files **In Order** (sequential loop) or **Shuffled** (no repeats per cycle), complete with an animated mini equalizer, track list, volume slider, and optional pause-on-break.
- **All-Day Progress Tracking** — Offline SQLite history storing completed sessions across all days with **Today**, **Streak**, and **All-Time** cards, a **7-day bar chart**, and **Week / Month / All** filters.
- **100% Offline & Private** — No accounts, no ads, no analytics, no internet required.

---

## The 6 Anime Video Themes

| Preview | Theme | Mood |
| :---: | :--- | :--- |
| <img src="assets/backgrounds/cat_sunset.jpg" width="160" alt="Cat Sunset" /> | **Cat Sunset** | Peach sky & sleepy breeze |
| <img src="assets/backgrounds/study_cat.jpg" width="160" alt="Study Cat" /> | **Study Cat** | Warm lamp & rainy window |
| <img src="assets/backgrounds/night_train.jpg" width="160" alt="Night Train" /> | **Night Train** | Starry ride & warm tea |
| <img src="assets/backgrounds/rainy_studio.jpg" width="160" alt="Rainy Studio" /> | **Rainy Studio** | Cozy cabin & fireplace |
| <img src="assets/backgrounds/golden_commute.jpg" width="160" alt="Golden Commute" /> | **Golden Commute** | Headphones & sunset rail |
| <img src="assets/backgrounds/rooftop_sunset.jpg" width="160" alt="Rooftop Sunset" /> | **Rooftop Sunset** | Coral clouds & city view |

---

## Download APK

Grab the latest release APK automatically built by GitHub Actions:

**[Releases → Latest APK (`cozy-pomodoro-v*.apk`)](https://github.com/Milkman-I/pomodoro-timer/releases/latest)**

Every push to `main` automatically runs tests, builds the release APK, increments the version tag (`v1`, `v2`, `v3`, …), and publishes a new GitHub Release.

---

## Architecture

Follows a clean layered MVVM layout:

```text
lib/
├── domain/models/          # Immutable models (PomodoroTheme, TimerConfig, TimerSession, DaySummary, PlaylistQueue)
├── data/
│   ├── services/           # SQLite, SharedPreferences, Android SAF MethodChannel, just_audio, notifications
│   └── repositories/       # SettingsRepository, ProgressRepository, MusicRepository
└── ui/
    ├── core/               # ThemeRegistry, AnimatedThemeBackground, GlassCard, CozyBottomNavBar
    └── features/
        ├── timer/          # TimerViewModel, MusicViewModel, TimerView, MusicPlayerBar, ThemePickerSheet
        └── progress/       # ProgressViewModel, ProgressView, WeeklyBarChart, DayHistoryTile
```

---

## Local Development

```bash
flutter pub get
flutter test
dart analyze
flutter build apk --release
```

### Music Folder Formats Supported
`.mp3`, `.m4a`, `.wav`, `.ogg`, `.flac`, `.aac`, `.opus`, `.wma`
