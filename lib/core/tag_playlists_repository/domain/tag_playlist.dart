import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';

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
}