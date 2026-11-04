import 'package:music_player/core/track_repository/domain/track_directory.dart';

class TrackDirectoryMapper {
  static Map<String, dynamic> toJson(TrackDirectory directory) => {
    'path': directory.path,
    'tracks': directory.tracks.toList(),
    'directories': directory.directories.map(toJson).toList(),
  };

  static TrackDirectory fromJson(Map<String, dynamic> json) => TrackDirectory(
    path: json['path'] as String,
    tracks: Set<String>.from(json['tracks'] as List),
    directories: (json['directories'] as List).map((item) => fromJson(Map<String, dynamic>.from(item as Map))).toSet(),
  );
}