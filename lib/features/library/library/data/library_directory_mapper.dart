import 'package:music_player/features/library/library/domain/library_directory.dart';

class LibraryDirectoryMapper {
  static Map<String, dynamic> toJson(LibraryDirectory directory) => {
    'path': directory.path,
    'tracks': directory.tracks.toList(),
    'directories': directory.directories.map(toJson).toList(),
  };

  static LibraryDirectory fromJson(Map<String, dynamic> json) => LibraryDirectory(
    path: json['path'] as String,
    tracks: Set<String>.from(json['tracks'] as List),
    directories: (json['directories'] as List).map((item) => fromJson(Map<String, dynamic>.from(item as Map))).toSet(),
  );
}