class Playlist {
  final String name;
  final String color;
  final Set<String> tracks;

  Playlist({
    required this.name,
    required this.color,
    required Set<String> tracks,
  }) : tracks = Set.unmodifiable(tracks);

  @override
  bool operator ==(Object other) => other is Playlist && other.name == name;

  @override
  int get hashCode => name.hashCode;

  Playlist copyWith({
    String? name,
    String? color,
    Set<String>? tracks,
  }) {
    return Playlist(
      name: name ?? this.name,
      color: color ?? this.color,
      tracks: tracks ?? this.tracks,
    );
  }
}