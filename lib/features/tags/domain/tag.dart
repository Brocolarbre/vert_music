class Tag {
  final String name;
  final String color;

  Tag({
    required this.name,
    required this.color,
  });

  @override
  bool operator ==(Object other) => other is Tag && other.name == name;

  @override
  int get hashCode => name.hashCode;
}