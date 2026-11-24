import 'package:vert_music/features/library/loader/domain/track.dart';

abstract class LoaderService {
  Future<Set<Track>> loadTracks(Set<String> tracks);
}