import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Wraps `just_audio` for reliable background playback of local `content://` URIs.
class AudioPlayerService {
  AudioPlayerService() : _player = AudioPlayer();

  final AudioPlayer _player;
  bool _sessionConfigured = false;

  Stream<bool> get playingStream => _player.playingStream;
  Stream<ProcessingState> get processingStateStream =>
      _player.processingStateStream;
  bool get isPlaying => _player.playing;

  Future<void> _ensureAudioSession() async {
    if (_sessionConfigured) return;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _sessionConfigured = true;
  }

  Future<void> loadAndPlay(String uri, {required double volume}) async {
    await _ensureAudioSession();
    await _player.setVolume(volume.clamp(0.0, 1.0));
    await _player.setAudioSource(AudioSource.uri(Uri.parse(uri)));
    await _player.play();
  }

  Future<void> load(String uri, {required double volume}) async {
    await _ensureAudioSession();
    await _player.setVolume(volume.clamp(0.0, 1.0));
    await _player.setAudioSource(AudioSource.uri(Uri.parse(uri)));
  }

  Future<void> play() async {
    await _ensureAudioSession();
    await _player.play();
  }

  Future<void> pause() => _player.pause();

  Future<void> stop() => _player.stop();

  Future<void> setVolume(double volume) =>
      _player.setVolume(volume.clamp(0.0, 1.0));

  Future<void> dispose() => _player.dispose();
}
