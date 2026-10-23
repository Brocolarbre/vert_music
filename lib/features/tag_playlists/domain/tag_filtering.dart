import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';

List<Track> filterTracks(List<Track> tracks, TagFilter filter) {
  return tracks.where((track) => filter.matches(track.tags.map((tag) => tag.name))).toList();
}