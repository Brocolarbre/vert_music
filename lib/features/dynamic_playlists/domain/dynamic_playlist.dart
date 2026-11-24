import 'package:music_player/features/dynamic_playlists/domain/tag_filter.dart';

class DynamicPlaylist {
  final String name;
  final String color;
  final TagFilter filter;

  const DynamicPlaylist({
    required this.name,
    required this.color,
    required this.filter,
  });

  @override
  bool operator ==(Object other) => other is DynamicPlaylist && other.name == name;

  @override
  int get hashCode => name.hashCode;

  DynamicPlaylist copyWith({
    String? name,
    String? color,
    TagFilter? filter,
  }) {
    return DynamicPlaylist(
      name: name ?? this.name,
      color: color ?? this.color,
      filter: filter ?? this.filter,
    );
  }
}