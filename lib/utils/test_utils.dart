import 'dart:io';

import 'package:music_player/utils/storage/application_directories.dart';
import 'package:music_player/utils/storage/application_files.dart';
import 'package:music_player/utils/storage/file_utils.dart';

class TestUtils {
  static Future<void> createTestData() async {
    await FileUtils.writeFileAsString('${(await ApplicationDirectories.getPath(ApplicationDirectory.documents))}/${ApplicationFiles.tags}',
      '''
{
    "Piano": { "color": "#0070BB" },
    "Guitar": { "color": "#FFEF00" }
}
'''
/*'''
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
    "Xylophone": { "color": "#00FF7F" },
    "Bagpipes": { "color": "#A9A9A9" },
    "Recorder": { "color": "#BDB76B" },
    "Triangle": { "color": "#00BFFF" },
    "Castanets": { "color": "#9932CC" },
    "Bongo": { "color": "#F4A460" },
    "Congas": { "color": "#FF69B4" },
    "Djembe": { "color": "#CD5C5C" },
    "Tabla": { "color": "#20B2AA" },
    "Sitar": { "color": "#778899" },
    "Didgeridoo": { "color": "#DEB887" },
    "Lute": { "color": "#6B8E23" },
    "Ukulele": { "color": "#C71585" },
    "Kalimba": { "color": "#00FA9A" },
    "Melodica": { "color": "#FF1493" },
    "Steel Drum": { "color": "#B8860B" },
    "Agogo": { "color": "#4169E1" },
    "Cowbell": { "color": "#DC143C" },
    "Guiro": { "color": "#00FF00" },
    "Vibraphone": { "color": "#483D8B" },
    "Tambourine": { "color": "#FFDAB9" },
    "Cymbals": { "color": "#B0C4DE" },
    "Bassoon": { "color": "#8FBC8F" },
    "French Horn": { "color": "#7FFF00" },
    "Piccolo": { "color": "#D8BFD8" },
    "Shaker": { "color": "#FF8C00" },
    "Zither": { "color": "#A0522D" },
    "Ocarina": { "color": "#7B68EE" },
    "Pan Flute": { "color": "#FFE4B5" },
    "Lyre": { "color": "#F08080" },
    "Organ": { "color": "#4682B4" },
    "Synth Pad": { "color": "#32CD32" },
    "Electric Guitar": { "color": "#C0C0C0" },
    "Acoustic Guitar": { "color": "#8B008B" },
    "Electric Bass": { "color": "#DC143C" },
    "Double Bass": { "color": "#FFB6C1" },
    "Baritone": { "color": "#A9A9A9" },
    "Contrabassoon": { "color": "#2F4F4F" },
    "Cornet": { "color": "#D2B48C" },
    "Euphonium": { "color": "#BDB76B" },
    "Sousaphone": { "color": "#00FFFF" },
    "Soprano Sax": { "color": "#FFD700" },
    "Alto Sax": { "color": "#DA70D6" },
    "Tenor Sax": { "color": "#B22222" },
    "Baritone Sax": { "color": "#00BFFF" },
    "Bass Clarinet": { "color": "#228B22" },
    "Contrabass Clarinet": { "color": "#8B0000" },
    "English Horn": { "color": "#808000" },
    "Bass Trombone": { "color": "#FF4500" },
    "Piccolo Trumpet": { "color": "#20B2AA" },
    "Flugelhorn": { "color": "#A0522D" },
    "Valve Trombone": { "color": "#6A5ACD" },
    "Marching Baritone": { "color": "#D2691E" },
    "Marching French Horn": { "color": "#00FA9A" },
    "Marching Tuba": { "color": "#B0E0E6" },
    "Marching Mellophone": { "color": "#F5DEB3" },
    "Recorder Alto": { "color": "#E9967A" },
    "Recorder Tenor": { "color": "#8B4513" },
    "Recorder Bass": { "color": "#B8860B" },
    "Contrabass Flute": { "color": "#00CED1" },
    "Piccolo Flute": { "color": "#FF6347" },
    "Electric Violin": { "color": "#9932CC" },
    "Electric Cello": { "color": "#7FFF00" },
    "Synth Lead": { "color": "#FF00FF" },
    "Synth Bass": { "color": "#191970" },
    "Synth Strings": { "color": "#FFD700" },
    "Synth Brass": { "color": "#2E8B57" },
    "Synth Choir": { "color": "#FF69B4" },
    "Synth Voice": { "color": "#8B008B" },
    "Synth Effects": { "color": "#4682B4" },
    "Synth Percussion": { "color": "#FFA07A" },
    "Claves": { "color": "#FFDEAD" },
    "Woodblock": { "color": "#8B0000" },
    "Temple Block": { "color": "#556B2F" },
    "Slapstick": { "color": "#00BFFF" },
    "Whistle": { "color": "#FF4500" },
    "Ratchet": { "color": "#D8BFD8" },
    "Vibraslap": { "color": "#A9A9A9" },
    "Flexatone": { "color": "#B22222" },
    "Wind Chimes": { "color": "#32CD32" },
    "Rainstick": { "color": "#F0E68C" }
}
'''*/
    );
  }

  static Future<void> clearApplicationData() async {
    await Future.wait([
      clearDirectoryData(await ApplicationDirectories.getPath(ApplicationDirectory.documents)),
      clearDirectoryData(await ApplicationDirectories.getPath(ApplicationDirectory.support)),
      clearDirectoryData(await ApplicationDirectories.getPath(ApplicationDirectory.cache)),
      clearDirectoryData(await ApplicationDirectories.getPath(ApplicationDirectory.temporary)),
    ]);
  }

  static Future<void> clearDirectoryData(String path) async {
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