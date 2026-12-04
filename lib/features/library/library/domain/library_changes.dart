class LibraryChanges {
  final Set<String> added;
  final Set<String> removed;
  final Set<String> modified;
  final Map<String, String> moved;
  final bool directoriesChanged;

  const LibraryChanges({
    this.added = const {},
    this.removed = const {},
    this.modified = const {},
    this.moved = const {},
    this.directoriesChanged = false,
  });

  bool get isEmpty => added.isEmpty && removed.isEmpty && modified.isEmpty && moved.isEmpty && !directoriesChanged;
}