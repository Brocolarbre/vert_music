import 'package:music_player/features/playlists/domain/playlist.dart';

class PlaylistMapper {
  static Map<String, dynamic> toJson(Playlist playlist) => {
    'name': playlist.name,
    'color': playlist.color,
    'tracks': playlist.tracks.toList(),
  };

  static Playlist fromJson(Map<String, dynamic> json) => Playlist(
    name: json['name'] as String,
    color: json['color'] as String,
    tracks: Set<String>.from(json['tracks'] as List<dynamic>),
  );
}