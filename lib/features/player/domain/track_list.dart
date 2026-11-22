import 'package:music_player/features/library/loader/domain/track.dart';

class TrackList {
  final List<Track> _tracks;
  int _currentTrack;

  TrackList(List<Track> tracks, int currentTrack)
    : _tracks = List.unmodifiable(tracks),
      _currentTrack = currentTrack;

  bool get hasCurrentTrack => _currentTrack >= 0 && _currentTrack < _tracks.length;
  List<Track> get tracks => _tracks;

  Track getCurrentTrack() {
    if (!hasCurrentTrack) {
      throw StateError('No current track selected');
    }
    
    return _tracks[_currentTrack];
  }

  Track getPreviousTrack() {
    if (!hasCurrentTrack) {
      throw StateError('No current track selected.');
    }

    return _tracks[_currentTrack == 0 ? _tracks.length - 1 : _currentTrack - 1];
  }

  Track getNextTrack() {
    if (!hasCurrentTrack) {
      throw StateError('No current track selected');
    }

    return _tracks[_currentTrack == _tracks.length - 1 ? 0 : _currentTrack + 1];
  }

  Track selectPreviousTrack() {
    if (!hasCurrentTrack) {
      throw StateError('No current track selected');
    }

    _currentTrack = _currentTrack == 0 ? _tracks.length - 1 : _currentTrack - 1;
    return _tracks[_currentTrack];
  }

  Track selectNextTrack() {
    if (!hasCurrentTrack) {
      throw StateError('No current track selected');
    }
    
    _currentTrack = _currentTrack == _tracks.length - 1 ? 0 : _currentTrack + 1;
    return _tracks[_currentTrack];
  }

  void deselectTrack() {
    _currentTrack = -1;
  }
}