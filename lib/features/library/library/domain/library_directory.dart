class LibraryDirectory {
  final String path;
  final Set<String> tracks;
  final Set<LibraryDirectory> directories;

  LibraryDirectory({
    required this.path,
    required this.tracks,
    required this.directories
  });
}