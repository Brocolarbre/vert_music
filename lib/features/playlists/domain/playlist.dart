class Playlist {
  final String name;
  final String color;
  final Set<String> tracks;

  const Playlist({
    required this.name,
    required this.color,
    required this.tracks,
  });

  @override
  bool operator ==(Object other) => other is Playlist && other.name == name;

  @override
  int get hashCode => name.hashCode;
}