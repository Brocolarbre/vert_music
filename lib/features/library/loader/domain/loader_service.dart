import 'package:music_player/features/library/loader/domain/track.dart';

abstract class LoaderService {
  Future<Set<Track>> loadTracks(Set<String> tracks);
}