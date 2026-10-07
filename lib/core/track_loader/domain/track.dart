import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';

class Track {
  String path;
  TrackMetadata metadata;
  List<TrackTag> tags;

  Track({
    required this.path,
    required this.metadata,
    required this.tags
  });
}