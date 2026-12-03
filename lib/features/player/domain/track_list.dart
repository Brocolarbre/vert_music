class TrackList {
  final List<String> paths;

  TrackList(Iterable<String> paths) : paths = List.unmodifiable(paths);

  bool get isEmpty => paths.isEmpty;
  int get length => paths.length;
  String operator [](int index) => paths[index];
}