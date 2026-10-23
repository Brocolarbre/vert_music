import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';

class TagPlaylistMapper {
  static Map<String, dynamic> toJson(TagPlaylist tagPlaylist) => {
    'name': tagPlaylist.name,
    'color': tagPlaylist.color,
    'filter': {
      'tags': tagPlaylist.filter.tags.toList(),
      'mode': tagPlaylist.filter.mode.name,
    },
  };

  static TagPlaylist fromJson(Map<String, dynamic> json) {
    final filterJson = json['filter'] as Map<String, dynamic>;

    return TagPlaylist(
      name: json['name'] as String,
      color: json['color'] as String,
      filter: TagFilter(
        tags: Set<String>.from(filterJson['tags'] as List<dynamic>),
        mode: TagMatchMode.values.byName(filterJson['mode'] as String),
      ),
    );
  }
}