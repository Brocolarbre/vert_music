import 'package:music_player/features/tag_playlists/domain/tag_filter.dart';

class TagPlaylist {
  final String name;
  final String color;
  final TagFilter filter;

  const TagPlaylist({
    required this.name,
    required this.color,
    required this.filter,
  });

  @override
  bool operator ==(Object other) => other is TagPlaylist && other.name == name;

  @override
  int get hashCode => name.hashCode;

  TagPlaylist copyWith({
    String? name,
    String? color,
    TagFilter? filter,
  }) {
    return TagPlaylist(
      name: name ?? this.name,
      color: color ?? this.color,
      filter: filter ?? this.filter,
    );
  }
}