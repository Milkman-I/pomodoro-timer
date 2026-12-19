import '../../domain/models/music_models.dart';
import '../services/saf_folder_service.dart';
import 'settings_repository.dart';

class MusicFolderResult {
  const MusicFolderResult({
    required this.uri,
    required this.displayName,
    required this.tracks,
  });

  final String uri;
  final String displayName;
  final List<MusicTrack> tracks;
}

class MusicRepository {
  MusicRepository({
    required SafFolderService safFolderService,
    required SettingsRepository settingsRepository,
  }) : _saf = safFolderService,
       _settings = settingsRepository;

  final SafFolderService _saf;
  final SettingsRepository _settings;

  Future<MusicFolderResult?> pickAndScanFolder() async {
    final folder = await _saf.pickFolder();
    if (folder == null) return null;
    await _settings.saveMusicFolder(folder.uri, folder.displayName);
    final tracks = await _saf.listAudioFiles(folder.uri);
    return MusicFolderResult(
      uri: folder.uri,
      displayName: folder.displayName,
      tracks: tracks,
    );
  }

  Future<MusicFolderResult?> restoreSavedFolder() async {
    final uri = _settings.loadMusicFolderUri();
    if (uri == null || uri.isEmpty) return null;
    final name = _settings.loadMusicFolderName() ?? 'Music Folder';
    try {
      final tracks = await _saf.listAudioFiles(uri);
      return MusicFolderResult(uri: uri, displayName: name, tracks: tracks);
    } catch (_) {
      return MusicFolderResult(uri: uri, displayName: name, tracks: const []);
    }
  }

  MusicPlayMode loadPlayMode() => _settings.loadMusicPlayMode();
  Future<void> savePlayMode(MusicPlayMode mode) =>
      _settings.saveMusicPlayMode(mode);

  double loadVolume() => _settings.loadMusicVolume();
  Future<void> saveVolume(double volume) => _settings.saveMusicVolume(volume);
}
