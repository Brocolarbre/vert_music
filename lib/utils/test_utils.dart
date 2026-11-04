import 'dart:io';

import 'package:music_player/utils/storage/application_directories.dart';
import 'package:music_player/utils/storage/application_files.dart';
import 'package:music_player/utils/storage/file_utils.dart';

class TestUtils {
  static Future<void> createApplicationData(ApplicationDirectories directories) async {
    await FileUtils.writeFileAsString('${directories.support}/${ApplicationFiles.tags}',
'''
{
    "Piano": { "color": "#0070BB" },
    "Guitar": { "color": "#FFEF00" },
    "Violin": { "color": "#8B0000" },
    "Drums": { "color": "#FF4500" },
    "Flute": { "color": "#00CED1" },
    "Cello": { "color": "#A0522D" },
    "Trumpet": { "color": "#FFD700" },
    "Saxophone": { "color": "#DAA520" },
    "Clarinet": { "color": "#2E8B57" },
    "Harp": { "color": "#E9967A" },
    "Oboe": { "color": "#4682B4" },
    "Bass": { "color": "#191970" },
    "Synthesizer": { "color": "#9400D3" },
    "Accordion": { "color": "#D2691E" },
    "Banjo": { "color": "#228B22" },
    "Mandolin": { "color": "#B22222" },
    "Trombone": { "color": "#708090" },
    "Tuba": { "color": "#556B2F" },
    "Harmonica": { "color": "#FF6347" },
    "Marimba": { "color": "#8B4513" },
    "Xylophone": { "color": "#00FF7F" }
}
'''
    );
  }

  static Future<void> clearApplicationData(ApplicationDirectories directories) async {
    await Future.wait([
      _clearDirectoryData(directories.documents),
      _clearDirectoryData(directories.support),
      _clearDirectoryData(directories.cache),
      _clearDirectoryData(directories.temporary),
    ]);
  }

  static Future<void> _clearDirectoryData(String path) async {
    final directory = Directory(path);

    if (!await directory.exists()) return;

    await for (final entity in directory.list()) {
      try {
      await entity.delete(recursive: true);
      } catch (error) {
        throw Exception('Failed to delete ${entity.path}: $error');
      }
    }
  }
}