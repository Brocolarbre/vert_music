import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:vert_music/core/utils/file_writer.dart';
import 'package:path/path.dart' as p;

class ArtworkCacheDataSource {
  static const int _maximumArtworkSize = 600;

  Future<String?> getCachedArtworkPath(String cacheDirectory, String trackPath) async {
    final path = p.join(cacheDirectory, _hashTrackPath(trackPath));
    final file = File(path);
    
    if (!await file.exists()) return null;

    return path;
  }

  Future<String?> save(String cacheDirectory, String trackPath, Uint8List bytes) async {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    final resized = img.copyResize(
      decoded,
      width: decoded.width >= decoded.height ? min(decoded.width, _maximumArtworkSize) : null,
      height: decoded.height > decoded.width ? min(decoded.height, _maximumArtworkSize) : null,
      interpolation: img.Interpolation.average,
    );

    final encoded = img.encodeJpg(resized, quality: 85);

    final path = p.join(cacheDirectory, _hashTrackPath(trackPath));
    await FileWriter.writeAsBytes(path, encoded);

    return path;
  }

  Future<void> delete(String cacheDirectory, String trackPath) async {
    final file = File(p.join(cacheDirectory, _hashTrackPath(trackPath)));

    if (await file.exists()) {
      await file.delete();
    }
  }

  String _hashTrackPath(String trackPath) {
    final hash = md5.convert(utf8.encode(trackPath)).toString();
    return '$hash.jpg';
  }
}