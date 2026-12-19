import '../../domain/models/music_models.dart';
import '../../domain/models/timer_models.dart';
import '../services/prefs_service.dart';

/// Persists theme, timer configuration, and music preferences locally.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final PrefsService _prefs;

  static const _kThemeId = 'theme_id';
  static const _kFocusMin = 'focus_minutes';
  static const _kShortBreakMin = 'short_break_minutes';
  static const _kLongBreakMin = 'long_break_minutes';
  static const _kKeepScreenOn = 'keep_screen_on';
  static const _kPauseMusicOnBreak = 'pause_music_on_break';
  static const _kMusicFolderUri = 'music_folder_uri';
  static const _kMusicFolderName = 'music_folder_name';
  static const _kMusicPlayMode = 'music_play_mode';
  static const _kMusicVolume = 'music_volume';

  String loadThemeId() => _prefs.getString(_kThemeId) ?? 'cat_sunset';
  Future<void> saveThemeId(String id) => _prefs.setString(_kThemeId, id);

  TimerConfig loadTimerConfig() => TimerConfig(
    focusMinutes: _prefs.getInt(_kFocusMin) ?? 25,
    shortBreakMinutes: _prefs.getInt(_kShortBreakMin) ?? 5,
    longBreakMinutes: _prefs.getInt(_kLongBreakMin) ?? 15,
    keepScreenOn: _prefs.getBool(_kKeepScreenOn) ?? true,
    pauseMusicOnBreak: _prefs.getBool(_kPauseMusicOnBreak) ?? false,
  );

  Future<void> saveTimerConfig(TimerConfig config) async {
    await _prefs.setInt(_kFocusMin, config.focusMinutes);
    await _prefs.setInt(_kShortBreakMin, config.shortBreakMinutes);
    await _prefs.setInt(_kLongBreakMin, config.longBreakMinutes);
    await _prefs.setBool(_kKeepScreenOn, config.keepScreenOn);
    await _prefs.setBool(_kPauseMusicOnBreak, config.pauseMusicOnBreak);
  }

  String? loadMusicFolderUri() => _prefs.getString(_kMusicFolderUri);
  String? loadMusicFolderName() => _prefs.getString(_kMusicFolderName);

  Future<void> saveMusicFolder(String uri, String name) async {
    await _prefs.setString(_kMusicFolderUri, uri);
    await _prefs.setString(_kMusicFolderName, name);
  }

  MusicPlayMode loadMusicPlayMode() {
    final raw = _prefs.getString(_kMusicPlayMode);
    return raw == MusicPlayMode.shuffled.name
        ? MusicPlayMode.shuffled
        : MusicPlayMode.inOrder;
  }

  Future<void> saveMusicPlayMode(MusicPlayMode mode) =>
      _prefs.setString(_kMusicPlayMode, mode.name);

  double loadMusicVolume() => (_prefs.getDouble(_kMusicVolume) ?? 0.7).clamp(0, 1);

  Future<void> saveMusicVolume(double volume) =>
      _prefs.setDouble(_kMusicVolume, volume.clamp(0, 1));
}
