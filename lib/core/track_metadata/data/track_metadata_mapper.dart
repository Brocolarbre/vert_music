import 'dart:convert';
import 'dart:typed_data';

import 'package:music_player/core/track_metadata/domain/track_metadata.dart';

class TrackMetadataMapper {
  static Map<String, dynamic> toJson(TrackMetadata metadata) => {
    'title': metadata.title,
    'artist': metadata.artist,
    'duration': metadata.duration,
    'image': base64Encode(metadata.image),
  };

  static TrackMetadata fromJson(Map<String, dynamic> json) => TrackMetadata(
    title: json['title'] as String,
    artist: json['artist'] as String,
    duration: json['duration'] as int,
    image: json['image'] is String ? base64Decode(json['image'] as String) : Uint8List(0),
  );
}