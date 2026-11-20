import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:music_player/features/library/metadata/domain/metadata.dart';
import 'package:path/path.dart';

class MetadataDataSource {
  Future<Metadata> loadMetadata(String path) async {
    final title = basenameWithoutExtension(path);

    try {
      final metadata = readMetadata(File(path), getImage: false);

      return Metadata(
        title: title,
        artist: metadata.artist ?? 'Unknown artist',
        duration: metadata.duration?.inMilliseconds ?? 0,
      );
    } catch (_) {
      return Metadata(
        title: title,
        artist: 'Unknown artist',
        duration: 0,
      );
    }
  }

  Future<Uint8List?> loadArtwork(String path) async {
    try {
      final metadata = readMetadata(File(path), getImage: true);
      if (metadata.pictures.isEmpty) return null;

      return metadata.pictures.first.bytes;
    } catch (_) {
      return null;
    }
  }
}