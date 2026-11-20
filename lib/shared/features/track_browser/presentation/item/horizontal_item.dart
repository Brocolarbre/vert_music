import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/item_card.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/item_description.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class HorizontalItem extends StatelessWidget {
  final CollectionItemData data;
  final double cardSize;

  const HorizontalItem({
    super.key,
    required this.data,
    required this.cardSize,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(ApplicationDimensions.radiusSmall),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SizedBox(
                width: cardSize,
                height: cardSize,
                child: ItemCard(
                  icon: data.icon,
                  borderRadius: ApplicationDimensions.radiusSmall
                ),
              ),
              SizedBox(width: ApplicationDimensions.spacingExtraSmall),
              Center(
                child: ItemDescription(
                  title: data.title,
                  subtitle: data.subtitle,
                ),
              ),
            ],
          ),
          Icon(Icons.keyboard_arrow_right),
        ],
      ),
    );
  }
}