import 'package:flutter/material.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/shared/widgets/tag/tag_item.dart';

class TagSelectionView extends StatelessWidget {
  final List<TrackTag> tags;
  final Set<String> selectedTags;
  final ValueChanged<String> onToggle;

  const TagSelectionView({
    super.key,
    required this.tags,
    required this.selectedTags,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return const Center(
        child: Text('No tags available'),
      );
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(4.0),
      child: Wrap(
        spacing: 4.0,
        runSpacing: 4.0,
        children: tags.map((tag) {
          return TagItem(
            tag: tag,
            isSelected: selectedTags.contains(tag.name),
            onTap: () => onToggle(tag.name),
          );
        }).toList(),
      ),
    );
  }
}