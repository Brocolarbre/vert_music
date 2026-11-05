import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

class TrackArtworkCacheDataSource {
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

    final temporaryFile = File('$path.tmp');

    await temporaryFile.writeAsBytes(bytes, flush: true);
    await temporaryFile.rename(path);

    return path;
  }
}