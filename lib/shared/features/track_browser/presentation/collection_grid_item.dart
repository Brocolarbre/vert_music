import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_card.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_description.dart';

class CollectionGridItem extends StatelessWidget {
  final CollectionItemData data;

  const CollectionGridItem({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CollectionCard(icon: data.icon),
          SizedBox(height: 4.0),
          SizedBox(
            width: 100.0,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: CollectionDescription(
                title: data.title,
                subtitle: data.subtitle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}