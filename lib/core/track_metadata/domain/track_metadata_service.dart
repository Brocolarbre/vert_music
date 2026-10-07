import 'package:music_player/core/track_metadata/domain/track_metadata.dart';

abstract class TrackMetadataService {
  Future<TrackMetadata> getTrackMetadata(String path);
}