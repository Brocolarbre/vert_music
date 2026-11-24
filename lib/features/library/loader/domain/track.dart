import 'package:vert_music/features/library/metadata/domain/metadata.dart';
import 'package:vert_music/features/tags/domain/tag.dart';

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