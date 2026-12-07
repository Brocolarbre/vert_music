import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:vert_music/core/utils/worker_pool.dart';
import 'package:vert_music/features/library/metadata/domain/metadata.dart';
import 'package:path/path.dart';

typedef RawMetadata = ({String title, String? artist, int duration});

class MetadataDataSource {
  final WorkerPool _workerPool;

  const MetadataDataSource(this._workerPool);

  Future<Metadata> loadMetadata(String path) async {
    final rawMetadata = await _workerPool.run(_readMetadata, path);
    return Metadata(title: rawMetadata.title, artist: rawMetadata.artist, duration: rawMetadata.duration);
  }

  Future<Uint8List?> loadArtwork(String path) async {
    return Isolate.run(() => _readArtwork(path));
  }
}

RawMetadata _readMetadata(String path) {
  final title = basenameWithoutExtension(path);

  try {
    final metadata = readMetadata(File(path), getImage: false);
    return (title: title, artist: metadata.artist, duration: metadata.duration?.inMilliseconds ?? 0);
  } catch (_) {
    return (title: title, artist: null, duration: 0);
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