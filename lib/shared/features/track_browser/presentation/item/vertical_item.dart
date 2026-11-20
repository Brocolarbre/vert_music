import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/item_card.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/item_description.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class VerticalItem extends StatelessWidget {
  final CollectionItemData data;

  const VerticalItem({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      onLongPress: data.onLongPress,
      borderRadius: BorderRadius.circular(ApplicationDimensions.radiusMedium),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ApplicationDimensions.radiusMedium),
          border: Border.all(
            color: data.selected
            ? Theme.of(context).colorScheme.primary
            : Colors.transparent,
            width: 2.0,
          ),
          color: data.selected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ItemCard(
                icon: data.icon,
                borderRadius: ApplicationDimensions.radiusMedium,
              ),
            ),
            const SizedBox(height: ApplicationDimensions.spacingExtraSmall),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingSmall),
              child: ItemDescription(
                title: data.title,
                subtitle: data.subtitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}