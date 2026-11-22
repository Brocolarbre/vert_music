import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:music_player/features/library/metadata/domain/metadata.dart';
import 'package:path/path.dart';

class MetadataDataSource {
  Future<Metadata> loadMetadata(String path) async {
    final result = await Isolate.run(() => _readMetadata(path));

    return Metadata(
      title: result['title'] as String,
      artist: result['artist'] as String,
      duration: result['duration'] as int,
    );
  }

  Future<Uint8List?> loadArtwork(String path) async {
    return Isolate.run(() => _readArtwork(path));
  }
}

Map<String, dynamic> _readMetadata(String path) {
  final title = basenameWithoutExtension(path);

  try {
    final metadata = readMetadata(File(path), getImage: false);

    return {
      'title': title,
      'artist': metadata.artist ?? 'Unknown artist',
      'duration': metadata.duration?.inMilliseconds ?? 0,
    };
  } catch (_) {
    return {
      'title': title,
      'artist': 'Unknown artist',
      'duration': 0,
    };
  }
}

Uint8List? _readArtwork(String path) {
  try {
    final metadata = readMetadata(File(path), getImage: true);
    if (metadata.pictures.isEmpty) return null;

    return metadata.pictures.first.bytes;
  } catch (_) {
    return null;
  }
}