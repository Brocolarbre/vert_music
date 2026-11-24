import 'package:music_player/features/library/metadata/domain/metadata.dart';

class MetadataMapper {
  static Map<String, dynamic> toJson(Metadata metadata) => {
    'title': metadata.title,
    'artist': metadata.artist,
    'duration': metadata.duration,
    'image_path': metadata.imagePath,
  };

  static Metadata fromJson(Map<String, dynamic> json) => Metadata(
    title: json['title'] as String,
    artist: json['artist'] as String?,
    duration: json['duration'] as int,
    imagePath: json['image_path'] as String?,
  );
}