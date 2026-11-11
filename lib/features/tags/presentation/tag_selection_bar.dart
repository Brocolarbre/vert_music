import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class TagSelectionBar extends StatelessWidget {
  final int selectedTagsCount;
  final VoidCallback onAssign;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TagSelectionBar({
    super.key,
    required this.selectedTagsCount,
    required this.onAssign,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.list),
          iconSize: ApplicationDimensions.iconMedium,
          onPressed: onAssign,
        ),
        IconButton(
          icon: const Icon(Icons.delete),
          iconSize: ApplicationDimensions.iconMedium,
          onPressed: onDelete,
        ),
        if (selectedTagsCount == 1)
          IconButton(
            icon: const Icon(Icons.edit),
            iconSize: ApplicationDimensions.iconMedium,
            onPressed: onEdit,
          ),
      ],
    );
  }
}