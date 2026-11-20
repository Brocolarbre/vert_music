import 'package:flutter/foundation.dart';
import 'package:music_player/features/tags/domain/tag.dart';
import 'package:music_player/features/tags/domain/tag_repository.dart';

class TagsPageController extends ChangeNotifier {
  final TagRepository tagRepository;

  Set<Tag> _tags = {};
  Map<String, Set<Tag>> _tracksTags = {};

  TagsPageController({required this.tagRepository});

  Set<Tag> get tags => Set.unmodifiable(_tags);
  Map<String, Set<Tag>> get tracksTags => Map.unmodifiable(_tracksTags);

  Future<void> load() async {
    _tags = await tagRepository.getTags();
    _tracksTags = await tagRepository.getTracksTags();

    notifyListeners();
  }

  Future<void> createTag(Tag tag) async {
    await tagRepository.createTag(tag);
    await load();
  }

  Future<void> removeTags(Set<String> tags) async {
    await tagRepository.removeTags(tags);
    await load();
  }

  Future<void> removeTag(String tag) async {
    await tagRepository.removeTag(tag);
    await load();
  }

  Future<void> editTag(String tag, Tag newTag) async {
    await tagRepository.editTag(tag, newTag);
    await load();
  }

  Future<void> addTagsToTracks(Set<String> tags, Set<String> tracks) async {
    await tagRepository.addTagsToTracks(tags, tracks);
    await load();   
  }

  Future<void> setTagTracks(String tag, Set<String> tracks) async {
    await tagRepository.setTagTracks(tag, tracks);
    await load();
  }
}