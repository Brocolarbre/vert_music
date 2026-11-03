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
      onLongPress: data.onLongPress,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //Expanded(
                /*SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxWidth,
                  child: CollectionCard(icon: data.icon),
                ),*/
                AspectRatio(
                  aspectRatio: 1,
                  child: CollectionCard(icon: data.icon),
                ),
                SizedBox(height: 4.0),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: CollectionDescription(
                    title: data.title,
                    subtitle: data.subtitle,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}