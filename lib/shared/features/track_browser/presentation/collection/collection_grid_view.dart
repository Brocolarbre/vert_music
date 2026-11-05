import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/vertical_item.dart';

class CollectionGridView extends StatelessWidget {
  final List<CollectionItemData> collections;

  final int itemsPerRow;
  final double spacing;

  CollectionGridView({
    super.key,
    required this.collections,
    this.itemsPerRow = 2,
    this.spacing = 12.0,
  }) {
    if (itemsPerRow <= 0) {
      throw ArgumentError.value(itemsPerRow, 'itemsPerRow', 'Must be greater than zero');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: itemsPerRow,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      itemCount: collections.length,
      itemBuilder: (context, index) {
        final collection = collections[index];

        return VerticalItem(
          key: ValueKey(collection.title),
          data: collection,
        );
      },
    );
  }
}