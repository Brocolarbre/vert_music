import 'package:flutter/material.dart';
import 'package:music_player/features/tags/domain/tag.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/core/utils/color_converter.dart';

class TagItem extends StatelessWidget {
  final Tag tag;
  final bool isSelected;
  final VoidCallback onTap;

  const TagItem({
    super.key,
    required this.tag,
    required this.isSelected,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final Color color = ColorConverter.hexadecimalToColor(tag.color);
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingSmall, vertical: ApplicationDimensions.spacingExtraSmall),
        decoration: BoxDecoration(
          border: Border.all(
            width: ApplicationDimensions.borderMedium,
            color: isSelected ? colorScheme.surface : color,
          ),
          borderRadius: BorderRadius.circular(ApplicationDimensions.radiusLarge),
          color: isSelected ? color : colorScheme.surface,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: ApplicationDimensions.iconExtraSmall,
              height: ApplicationDimensions.iconExtraSmall,
              decoration: BoxDecoration(
                color: isSelected ? colorScheme.surface : color,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: ApplicationDimensions.spacingSmall),
            Text(
              tag.name,
              style: TextStyle(
                color: isSelected ? colorScheme.surface : color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}