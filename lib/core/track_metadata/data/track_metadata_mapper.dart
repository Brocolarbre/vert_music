import 'package:music_player/core/track_metadata/domain/track_metadata.dart';

class TrackMetadataMapper {
  static Map<String, dynamic> toJson(TrackMetadata metadata) => {
    'title': metadata.title,
    'artist': metadata.artist,
    'duration': metadata.duration,
    'image_path': metadata.imagePath,
  };

  static TrackMetadata fromJson(Map<String, dynamic> json) => TrackMetadata(
    title: json['title'] as String,
    artist: json['artist'] as String,
    duration: json['duration'] as int,
    imagePath: json['image_path'] as String?,
  );
}