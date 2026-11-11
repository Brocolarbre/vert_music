import 'package:flutter/material.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/shared/widgets/tag/tag_item.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class TagSelectionView extends StatelessWidget {
  final Set<TrackTag> tags;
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
      padding: const EdgeInsets.all(ApplicationDimensions.spacingSmall),
      child: Wrap(
        spacing: ApplicationDimensions.spacingExtraSmall,
        runSpacing: ApplicationDimensions.spacingSmall,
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