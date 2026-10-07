import 'dart:io';

import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:path/path.dart';

class TrackRepositoryDataSource {
  Future<List<String>> findTracks(String path) async {
    return await FileSystemEntity.isDirectory(path) ? _findTracksRecursively(Directory(path)) : [];
  }

  Future<TrackDirectory> findDirectories(String path) async {
    return await FileSystemEntity.isDirectory(path) ? _findTracksDirectoriesRecursively(Directory(path)) : TrackDirectory(path: path, tracks: [], directories: []);
  }

  Future<List<String>> _findTracksRecursively(Directory directory) async {
    List<String> tracks = [];

    await for(var entity in directory.list(recursive: true)) {
      if (!basename(entity.path).startsWith('.')) {
        if(entity is File && _isAudioFile(entity)) {
          tracks.add(entity.path);
        }
      }
    }

    return tracks;
  }

  Future<TrackDirectory> _findTracksDirectoriesRecursively(Directory directory) async {
    List<String> tracks = [];
    List<TrackDirectory> directories = [];

    await for(var entity in directory.list(recursive: false)) {
      if (!basename(entity.path).startsWith('.')) {
        if(entity is File && _isAudioFile(entity)) {
          tracks.add(entity.path);
        } else if(entity is Directory) {
          directories.add(await _findTracksDirectoriesRecursively(entity));
        }
      }
    }

    return TrackDirectory(path: directory.path, tracks: tracks, directories: directories);
  }

  bool _isAudioFile(File file) {
    final path = file.path.toLowerCase();
    const extensions = ['.mp3', '.wav', '.m4a', '.ogg'];
    return extensions.any((extension) => path.endsWith(extension));
  }
}