import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/vertical_item.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class CollectionGridView extends StatelessWidget {
  final List<CollectionItemData> collections;

  final int itemsPerRow;
  final double spacing;

  const CollectionGridView({
    super.key,
    required this.collections,
    this.itemsPerRow = 2,
    this.spacing = ApplicationDimensions.spacingMedium,
  }) : assert(itemsPerRow > 0);

  @override
  Widget build(BuildContext context) {
    return SliverMasonryGrid.count(
      crossAxisCount: itemsPerRow,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      childCount: collections.length,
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