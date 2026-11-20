import 'package:music_player/features/library/loader/domain/track.dart';

class TrackList {
  final List<Track> tracks;
  int currentTrack;

  TrackList(List<Track> tracks, this.currentTrack) : tracks = List.unmodifiable(tracks);

  bool get hasCurrentTrack => currentTrack >= 0 && currentTrack < tracks.length;

  Track getCurrentTrack() {
    if (!hasCurrentTrack) {
      throw StateError('No current track selected');
    }
    
    return tracks[currentTrack];
  }

  Track getPreviousTrack() {
    return tracks[currentTrack == 0 ? tracks.length - 1 : currentTrack - 1];
  }

  Track getNextTrack() {
    return tracks[currentTrack == tracks.length - 1 ? 0 : currentTrack + 1];
  }

  Track selectPreviousTrack() {
    currentTrack = currentTrack == 0 ? tracks.length - 1 : currentTrack - 1;
    return tracks[currentTrack];
  }

  Track selectNextTrack() {
    currentTrack = currentTrack == tracks.length - 1 ? 0 : currentTrack + 1;
    return tracks[currentTrack];
  }
}