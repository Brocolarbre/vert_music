import 'dart:typed_data';

class TrackMetadata {
  final String title;
  final String artist;
  final int duration;
  final Uint8List image;

  TrackMetadata({
    required this.title,
    required this.artist,
    required this.duration,
    required this.image,
  });
}