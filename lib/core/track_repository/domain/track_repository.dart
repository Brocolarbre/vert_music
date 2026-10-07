import 'package:music_player/core/track_repository/domain/track_directory.dart';

abstract class TrackRepository {
  Future<List<String>> getTracks(String path);
  Future<TrackDirectory> getDirectories(String path);
}