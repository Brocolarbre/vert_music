import 'package:music_player/core/track_loader/domain/track.dart';

abstract class TrackLoader {
  Future<List<Track>> loadTracks(List<String> paths);
}