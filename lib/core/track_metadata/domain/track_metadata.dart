import 'dart:typed_data';

class TrackMetadata {
  String title;
  String artist;
  int duration;
  Uint8List image;

  TrackMetadata({
    required this.title,
    required this.artist,
    required this.duration,
    required this.image,
  });
}