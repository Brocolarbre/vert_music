import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/item_card.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/item_description.dart';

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
      borderRadius: BorderRadius.circular(12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SizedBox(
                width: cardSize,
                height: cardSize,
                child: ItemCard(icon: data.icon),
              ),
              SizedBox(width: 4.0),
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