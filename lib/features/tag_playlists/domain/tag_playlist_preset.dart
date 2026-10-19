import 'package:music_player/features/tag_playlists/domain/tag_filter.dart';

class TagPlaylistPreset {
  final String name;
  final Set<String> tagNames;
  final TagMatchMode matchMode;

  const TagPlaylistPreset({
    required this.name,
    required this.tagNames,
    this.matchMode = TagMatchMode.all,
  });
}