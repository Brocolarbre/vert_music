class TrackTag {
  final String name;
  final String color;

  TrackTag({
    required this.name,
    required this.color,
  });

  @override
  bool operator ==(Object other) => other is TrackTag && other.name == name;

  @override
  int get hashCode => name.hashCode;
}