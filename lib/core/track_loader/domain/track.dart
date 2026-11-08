import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';

class Track {
  final String path;
  final TrackMetadata metadata;
  Set<TrackTag> tags;
  bool isFavorite;

  Track({
    required this.path,
    required this.metadata,
    required this.tags,
    required this.isFavorite,
  });
}