import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

class ArtworkCacheDataSource {
  static const int _maximumArtworkSize = 600;

  String hashTrackPath(String trackPath) {
    final hash = md5.convert(utf8.encode(trackPath)).toString();
    return '$hash.jpg';
  }

  Future<String?> getCachedArtworkPath(String cacheDirectory, String trackPath) async {
    final path = p.join(cacheDirectory, hashTrackPath(trackPath));
    final file = File(path);
    
    if (!await file.exists()) return null;

    return path;
  }

  Future<String> save(String cacheDirectory, String trackPath, Uint8List bytes) async {
    final path = p.join(cacheDirectory, hashTrackPath(trackPath));
    final file = File(path);
    
    await file.parent.create(recursive: true);

    final decoded = img.decodeImage(bytes);

    if (decoded == null) {
      throw const FormatException('Unable to decode artwork');
    }

    final resized = img.copyResize(
      decoded,
      width: decoded.width >= decoded.height ? min(decoded.width, _maximumArtworkSize) : null,
      height: decoded.height > decoded.width ? min(decoded.height, _maximumArtworkSize) : null,
      interpolation: img.Interpolation.average,
    );

    final encoded = img.encodeJpg(resized, quality: 85);

    final temporaryFile = File('$path.tmp');

    await temporaryFile.writeAsBytes(encoded, flush: true);
    await temporaryFile.rename(path);

    return path;
  }
}