class TrackMetadata {
  final String title;
  final String artist;
  final int duration;
  final String? imagePath;

  TrackMetadata({
    required this.title,
    required this.artist,
    required this.duration,
    this.imagePath,
  });

  TrackMetadata copyWith({
    Object? imagePath = _unset,
  }) {
    return TrackMetadata(
      title: title,
      artist: artist,
      duration: duration,
      imagePath: identical(imagePath, _unset)
        ? this.imagePath
        : imagePath as String?,
    );
  }
}

const _unset = Object();