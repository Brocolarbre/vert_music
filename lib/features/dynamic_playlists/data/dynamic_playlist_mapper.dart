import 'package:music_player/features/dynamic_playlists/domain/tag_filter.dart';
import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist.dart';

class DynamicPlaylistMapper {
  static Map<String, dynamic> toJson(DynamicPlaylist dynamicPlaylist) => {
    'name': dynamicPlaylist.name,
    'color': dynamicPlaylist.color,
    'filter': {
      'tags': dynamicPlaylist.filter.tags.toList(),
      'mode': dynamicPlaylist.filter.mode.name,
    },
  };

  static DynamicPlaylist fromJson(Map<String, dynamic> json) {
    final filterJson = json['filter'] as Map<String, dynamic>;

    return DynamicPlaylist(
      name: json['name'] as String,
      color: json['color'] as String,
      filter: TagFilter(
        tags: Set<String>.from(filterJson['tags'] as List<dynamic>),
        mode: TagMatchMode.values.byName(filterJson['mode'] as String),
      ),
    );
  }
}