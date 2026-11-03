import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:path/path.dart';

class TrackMetadataDataSource {
  Future<TrackMetadata> loadTrackMetadata(String path) async {
    final title = basenameWithoutExtension(path);

    try {
      final metadata = readMetadata(File(path), getImage: false);

      return TrackMetadata(
        title: title,
        artist: metadata.artist ?? 'Unknown artist',
        duration: metadata.duration?.inMilliseconds ?? 0,
        image: metadata.pictures.isNotEmpty ? metadata.pictures.first.bytes : Uint8List(0),
      );
    } catch (_) {
      return TrackMetadata(
        title: title,
        artist: 'Unknown artist',
        duration: 0,
        image: Uint8List(0),
      );
    }
  }
}