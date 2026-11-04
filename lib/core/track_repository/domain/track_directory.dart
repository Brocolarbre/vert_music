class TrackDirectory {
  final String path;
  final Set<String> tracks;
  final Set<TrackDirectory> directories;

  TrackDirectory({
    required this.path,
    required this.tracks,
    required this.directories
  });
}