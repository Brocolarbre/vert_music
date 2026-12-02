import 'package:vert_music/features/library/metadata/domain/metadata.dart';

class MetadataMapper {
  static Map<String, Object?> toRow(String trackId, Metadata metadata) => {
    'track_id': trackId,
    'title': metadata.title,
    'artist': metadata.artist,
    'duration': metadata.duration,
    'image_path': metadata.imagePath,
  };

  static Metadata fromRow(Map<String, Object?> row) => Metadata(
    title: row['title'] as String,
    artist: row['artist'] as String?,
    duration: row['duration'] as int,
    imagePath: row['image_path'] as String?,
  );
}