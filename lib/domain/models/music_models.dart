import 'dart:math';

enum MusicPlayMode {
  inOrder('In Order'),
  shuffled('Shuffled');

  const MusicPlayMode(this.label);

  final String label;
}

class MusicTrack {
  const MusicTrack({required this.name, required this.uri});

  final String name;
  final String uri;

  /// Friendly display title without common audio file extensions.
  String get displayTitle {
    final dot = name.lastIndexOf('.');
    if (dot > 0) return name.substring(0, dot);
    return name;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MusicTrack &&
          runtimeType == other.runtimeType &&
          uri == other.uri;

  @override
  int get hashCode => uri.hashCode;
}

/// Manages playlist ordering for both sequential loop and shuffle-no-repeat.
class PlaylistQueue {
  PlaylistQueue({
    required List<MusicTrack> tracks,
    this._mode = MusicPlayMode.inOrder,
    Random? random,
  }) : _tracks = List<MusicTrack>.unmodifiable(tracks),
       _random = random ?? Random() {
    _rebuildOrder(keepCurrentTrack: false);
  }

  final List<MusicTrack> _tracks;
  MusicPlayMode _mode;
  final Random _random;

  List<int> _order = <int>[];
  int _position = 0;

  List<MusicTrack> get tracks => _tracks;
  MusicPlayMode get mode => _mode;
  bool get isEmpty => _tracks.isEmpty;
  int get length => _tracks.length;

  MusicTrack? get currentTrack {
    if (_order.isEmpty) return null;
    return _tracks[_order[_position]];
  }

  int get currentOriginalIndex => _order.isEmpty ? -1 : _order[_position];

  void setMode(MusicPlayMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    _rebuildOrder(keepCurrentTrack: true);
  }

  void jumpToOriginalIndex(int originalIndex) {
    if (_tracks.isEmpty || originalIndex < 0 || originalIndex >= _tracks.length) {
      return;
    }
    final pos = _order.indexOf(originalIndex);
    if (pos != -1) {
      _position = pos;
    } else {
      _position = 0;
    }
  }

  MusicTrack? next() {
    if (_order.isEmpty) return null;
    if (_order.length == 1) return currentTrack;

    if (_position + 1 < _order.length) {
      _position++;
    } else {
      if (_mode == MusicPlayMode.shuffled) {
        final previousTrackIdx = _order[_position];
        _order = _shuffledIndices(_tracks.length);
        // Avoid repeating the same track back-to-back across shuffle cycles.
        if (_order.length > 1 && _order.first == previousTrackIdx) {
          final swapIdx = 1 + _random.nextInt(_order.length - 1);
          final tmp = _order[0];
          _order[0] = _order[swapIdx];
          _order[swapIdx] = tmp;
        }
      }
      _position = 0;
    }
    return currentTrack;
  }

  MusicTrack? previous() {
    if (_order.isEmpty) return null;
    if (_order.length == 1) return currentTrack;
    _position = (_position - 1 + _order.length) % _order.length;
    return currentTrack;
  }

  void _rebuildOrder({required bool keepCurrentTrack}) {
    if (_tracks.isEmpty) {
      _order = <int>[];
      _position = 0;
      return;
    }

    final activeOriginal =
        keepCurrentTrack && _order.isNotEmpty ? _order[_position] : null;

    if (_mode == MusicPlayMode.inOrder) {
      _order = List<int>.generate(_tracks.length, (i) => i);
      _position = activeOriginal ?? 0;
    } else {
      _order = _shuffledIndices(_tracks.length);
      if (activeOriginal != null) {
        final idx = _order.indexOf(activeOriginal);
        if (idx > 0) {
          final tmp = _order[0];
          _order[0] = _order[idx];
          _order[idx] = tmp;
        }
      }
      _position = 0;
    }
  }

  List<int> _shuffledIndices(int count) {
    final list = List<int>.generate(count, (i) => i);
    for (var i = list.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }
}
