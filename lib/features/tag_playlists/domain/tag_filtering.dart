import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';

Set<String> filterTracks(Map<String, Set<TrackTag>> trackTags, TagFilter filter) {
  return trackTags.entries
    .where((entry) => filter.matches(entry.value.map((tag) => tag.name)))
    .map((entry) => entry.key)
    .toSet();
}