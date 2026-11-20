import 'package:music_player/features/library/metadata/domain/metadata.dart';
import 'package:music_player/features/tags/domain/tag.dart';

class Track {
  final String path;
  final Metadata metadata;
  Set<Tag> tags;

  Track({
    required this.path,
    required this.metadata,
    required this.tags,
  });
}