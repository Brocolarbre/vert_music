import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';

class TagPlaylistMapper {
  static Map<String, dynamic> toJson(TagPlaylist tagPlaylist) => {
    'name': tagPlaylist.name,
    'color': tagPlaylist.color,
    'tags': tagPlaylist.tags.toList(),
  };

  static TagPlaylist fromJson(Map<String, dynamic> json) => TagPlaylist(
    name: json['name'] as String,
    color: json['color'] as String,
    tags: Set<String>.from(json['tags'] as List<dynamic>),
  );
}