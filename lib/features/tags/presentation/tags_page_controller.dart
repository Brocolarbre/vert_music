import 'package:flutter/foundation.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';

class TagsPageController extends ChangeNotifier {
  final TrackTagsService tagsService;

  Set<TrackTag> _tags = {};
  Map<String, Set<TrackTag>> _tracksTags = {};

  TagsPageController({ required this.tagsService });

  Set<TrackTag> get tags => Set.unmodifiable(_tags);
  Map<String, Set<TrackTag>> get tracksTags => Map.unmodifiable(_tracksTags);

  Future<void> load() async {
    _tags = await tagsService.getTags();
    _tracksTags = await tagsService.getTracksTags();

    notifyListeners();
  }

  Future<void> createTag(TrackTag tag) async {
    await tagsService.createTag(tag);
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> removeTags(Set<String> tags) async {
    await tagsService.removeTags(tags);
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> removeTag(String tag) async {
    await tagsService.removeTag(tag);
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> editTag(String tag, TrackTag newTag) async {
    await tagsService.editTag(tag, newTag);
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> addTagsToTracks(Set<String> tags, Set<String> tracks) async {
    await tagsService.addTagsToTracks(tags, tracks);

    _tracksTags = await tagsService.getTracksTags();
    notifyListeners();    
  }

  Future<void> setTagTracks(String tag, Set<String> tracks) async {
    await tagsService.setTagTracks(tag, tracks);

    _tracksTags = await tagsService.getTracksTags();
    notifyListeners();
  }
}