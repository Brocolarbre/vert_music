class TrackDirectory {
  String path;
  List<String> tracks;
  List<TrackDirectory> directories;

  TrackDirectory({
    required this.path,
    required this.tracks,
    required this.directories
  });
}