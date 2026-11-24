import 'package:flutter/material.dart';
import 'package:music_player/features/tags/domain/tag.dart';
import 'package:music_player/shared/widgets/tag_item.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';

class TagSelectionView extends StatelessWidget {
  final Set<Tag> tags;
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
    final t = Translations.of(context);
    
    if (tags.isEmpty) {
      return Center(
        child: Text(t.tagsEmpty),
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