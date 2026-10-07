import 'package:music_player/core/track_loader/domain/track.dart';

class TrackList {
  final List<Track> tracks;
  int currentTrack;

  TrackList(List<Track> tracks, this.currentTrack) : tracks = List.unmodifiable(tracks);

  Track getCurrentTrack() {
    return tracks[currentTrack];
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