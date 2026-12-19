import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../data/repositories/music_repository.dart';
import '../../../../data/services/audio_player_service.dart';
import '../../../../domain/models/music_models.dart';

/// Manages user-selected folder music playback (In Order / Shuffled).
class MusicViewModel extends ChangeNotifier {
  MusicViewModel({
    required MusicRepository musicRepository,
    required AudioPlayerService audioPlayerService,
  }) : _repo = musicRepository,
       _audio = audioPlayerService {
    _playMode = _repo.loadPlayMode();
    _volume = _repo.loadVolume();
    _queue = PlaylistQueue(tracks: const [], mode: _playMode);

    _playingSub = _audio.playingStream.listen((playing) {
      if (_isPlaying != playing) {
        _isPlaying = playing;
        notifyListeners();
      }
    });

    _stateSub = _audio.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _advanceAfterComplete();
      }
    });
  }

  final MusicRepository _repo;
  final AudioPlayerService _audio;

  StreamSubscription<bool>? _playingSub;
  StreamSubscription<ProcessingState>? _stateSub;

  late MusicPlayMode _playMode;
  late double _volume;
  late PlaylistQueue _queue;

  String? _folderName;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasLoadedSource = false;
  bool _disposed = false;
  String? _errorMessage;

  String? get folderName => _folderName;
  MusicPlayMode get playMode => _playMode;
  double get volume => _volume;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<MusicTrack> get tracks => _queue.tracks;
  MusicTrack? get currentTrack => _queue.currentTrack;
  bool get hasFolder => _folderName != null && _queue.tracks.isNotEmpty;

  Future<void> restoreFolder() async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _repo.restoreSavedFolder();
      if (result != null) {
        _folderName = result.displayName;
        _queue = PlaylistQueue(tracks: result.tracks, mode: _playMode);
        _hasLoadedSource = false;
        _errorMessage = result.tracks.isEmpty
            ? 'No audio files found in "${result.displayName}".'
            : null;
      }
    } catch (_) {
      _errorMessage = 'Could not restore music folder.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pickFolder() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _repo.pickAndScanFolder();
      if (result == null) {
        return;
      }
      _folderName = result.displayName;
      _queue = PlaylistQueue(tracks: result.tracks, mode: _playMode);
      _hasLoadedSource = false;
      if (result.tracks.isEmpty) {
        _errorMessage = 'No audio files found in "${result.displayName}".';
        await _audio.stop();
      } else {
        await _loadCurrentTrack(autoPlay: true);
      }
    } catch (e) {
      _errorMessage = 'Could not open folder.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (_queue.isEmpty) {
      await pickFolder();
      return;
    }
    if (_isPlaying) {
      await _audio.pause();
    } else if (!_hasLoadedSource) {
      await _loadCurrentTrack(autoPlay: true);
    } else {
      await _audio.play();
    }
  }

  Future<void> pauseIfPlaying() async {
    if (_isPlaying) {
      await _audio.pause();
    }
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;
    _queue.next();
    await _loadCurrentTrack(autoPlay: _isPlaying || _hasLoadedSource);
    notifyListeners();
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    _queue.previous();
    await _loadCurrentTrack(autoPlay: _isPlaying || _hasLoadedSource);
    notifyListeners();
  }

  Future<void> playTrackAt(int originalIndex) async {
    if (_queue.isEmpty) return;
    _queue.jumpToOriginalIndex(originalIndex);
    await _loadCurrentTrack(autoPlay: true);
    notifyListeners();
  }

  Future<void> togglePlayMode() async {
    _playMode = _playMode == MusicPlayMode.inOrder
        ? MusicPlayMode.shuffled
        : MusicPlayMode.inOrder;
    _queue.setMode(_playMode);
    await _repo.savePlayMode(_playMode);
    notifyListeners();
  }

  Future<void> setVolume(double newVolume) async {
    _volume = newVolume.clamp(0.0, 1.0);
    await _audio.setVolume(_volume);
    await _repo.saveVolume(_volume);
    notifyListeners();
  }

  Future<void> _advanceAfterComplete() async {
    if (_queue.isEmpty) return;
    _queue.next();
    await _loadCurrentTrack(autoPlay: true);
    notifyListeners();
  }

  Future<void> _loadCurrentTrack({required bool autoPlay}) async {
    final track = _queue.currentTrack;
    if (track == null) return;
    try {
      if (autoPlay) {
        await _audio.loadAndPlay(track.uri, volume: _volume);
      } else {
        await _audio.load(track.uri, volume: _volume);
      }
      _hasLoadedSource = true;
      _errorMessage = null;
    } catch (_) {
      _errorMessage = 'Could not play "${track.displayTitle}".';
      _hasLoadedSource = false;
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _playingSub?.cancel();
    _stateSub?.cancel();
    _audio.dispose();
    super.dispose();
  }
}
