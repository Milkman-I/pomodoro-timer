import 'package:flutter/services.dart';

import '../../domain/models/music_models.dart';

class SelectedFolder {
  const SelectedFolder({required this.uri, required this.displayName});

  final String uri;
  final String displayName;
}

/// Bridges Flutter to Android Storage Access Framework (`ACTION_OPEN_DOCUMENT_TREE`).
class SafFolderService {
  static const MethodChannel _channel = MethodChannel(
    'net.pomodor.anime/saf_folder',
  );

  Future<SelectedFolder?> pickFolder() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('pickFolder');
    if (raw == null) return null;
    final uri = raw['uri'] as String?;
    final name = raw['displayName'] as String?;
    if (uri == null || uri.isEmpty) return null;
    return SelectedFolder(
      uri: uri,
      displayName: (name == null || name.isEmpty) ? 'Music Folder' : name,
    );
  }

  Future<List<MusicTrack>> listAudioFiles(String treeUri) async {
    final rawList = await _channel.invokeListMethod<dynamic>(
      'listAudioFiles',
      {'treeUri': treeUri},
    );
    if (rawList == null) return const [];

    final tracks = <MusicTrack>[];
    for (final item in rawList) {
      if (item is Map) {
        final name = item['name']?.toString();
        final uri = item['uri']?.toString();
        if (name != null && uri != null && uri.isNotEmpty) {
          tracks.add(MusicTrack(name: name, uri: uri));
        }
      }
    }
    return tracks;
  }
}
