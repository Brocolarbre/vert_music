import 'dart:io';

import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:path/path.dart' as p;

class TrackRepositoryDataSource {
  static const Set<String> _audioExtensions = {
    '.mp3',
    '.wav',
    '.m4a',
    '.ogg',
    '.flac',
    '.aac',
    '.opus',
  };

  Future<Set<String>> findTracks(String path) async {
    final directory = Directory(path);

    if (!await directory.exists()) return {};

    final tracks = <String>{};

    await for (final entity in directory.list(recursive: true, followLinks: false)) {
      if (_isHidden(entity.path)) continue;

      if (entity is File && _isAudioFile(entity.path)) {
        tracks.add(entity.path);
      }
    }

    return tracks;
  }

  Future<TrackDirectory> findDirectories(String path) async {
    final directory = Directory(path);

    if (!await directory.exists()) {
      return TrackDirectory(path: path, tracks: {}, directories: {});
    }

    return _buildDirectoryTree(directory);
  }

  Future<TrackDirectory> _buildDirectoryTree(Directory directory) async {
    final tracks = <String>{};
    final directories = <TrackDirectory>{};

    await for (final entity in directory.list(recursive: false, followLinks: false)) {
      if (_isHidden(entity.path)) continue;

      if (entity is File && _isAudioFile(entity.path)) {
        tracks.add(entity.path);
      } else if (entity is Directory) {
        directories.add(await _buildDirectoryTree(entity));
      }
    }

    return TrackDirectory(path: directory.path, tracks: tracks, directories: directories);
  }

  bool _isHidden(String path) {
    return p.basename(path).startsWith('.');
  }

  bool _isAudioFile(String path) {
    return _audioExtensions.contains(p.extension(path).toLowerCase());
  }
}