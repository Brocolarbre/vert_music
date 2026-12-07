import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:vert_music/core/utils/file_writer.dart';
import 'package:path/path.dart' as p;
import 'package:vert_music/core/utils/worker_pool.dart';

const int _maximumArtworkSize = 600;

class ArtworkCacheDataSource {
  final WorkerPool _workerPool;

  const ArtworkCacheDataSource(this._workerPool);

  Future<String?> getCachedArtworkPath(String cacheDirectory, String trackPath) async {
    final path = p.join(cacheDirectory, _hashTrackPath(trackPath));
    return await File(path).exists() ? path : null;
  }

  Future<String?> extractAndSave(String cacheDirectory, String trackPath) {
    final outputPath = p.join(cacheDirectory, _hashTrackPath(trackPath));
    return _workerPool.run(_extractArtwork, (trackPath: trackPath, outputPath: outputPath));
  }

  Future<void> delete(String cacheDirectory, String trackPath) async {
    final file = File(p.join(cacheDirectory, _hashTrackPath(trackPath)));
    if (await file.exists()) await file.delete();
  }

  String _hashTrackPath(String trackPath) => '${md5.convert(utf8.encode(trackPath))}.jpg';
}

String? _extractArtwork(({String trackPath, String outputPath}) arguments) {
  try {
    final metadata = readMetadata(File(arguments.trackPath), getImage: true);
    if (metadata.pictures.isEmpty) return null;

    final decoded = img.decodeImage(metadata.pictures.first.bytes);
    if (decoded == null) return null;

    final resized = img.copyResize(
      decoded,
      width: decoded.width >= decoded.height ? min(decoded.width, _maximumArtworkSize) : null,
      height: decoded.height > decoded.width ? min(decoded.height, _maximumArtworkSize) : null,
      interpolation: img.Interpolation.average,
    );

    final output = File(arguments.outputPath);
    output.parent.createSync(recursive: true);

    final temporary = File('${arguments.outputPath}.tmp');
    temporary.writeAsBytesSync(img.encodeJpg(resized, quality: 85), flush: true);
    temporary.renameSync(arguments.outputPath);

    return arguments.outputPath;
  } catch (_) {
    return null;
  }
}