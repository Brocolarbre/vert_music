class Metadata {
  final String title;
  final String? artist;
  final int duration;
  final String? imagePath;

  Metadata({
    required this.title,
    required this.artist,
    required this.duration,
    this.imagePath,
  });

  Metadata copyWith({
    Object? imagePath = _unset,
  }) {
    return Metadata(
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