import 'package:music_player/core/track_loader/domain/track.dart';

abstract class TrackLoader {
  Future<Set<Track>> loadTracks(Set<String> paths);
}