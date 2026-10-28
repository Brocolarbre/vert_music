import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_grid_item.dart';

class CollectionGridView extends StatelessWidget {
  final List<CollectionItemData> collections;

  const CollectionGridView({
    super.key,
    required this.collections,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.0,
        mainAxisSpacing: 12.0,
        childAspectRatio: 1.0,
      ),
      itemCount: collections.length,
      itemBuilder: (context, index) {
        final collection = collections[index];

        return CollectionGridItem(
          key: ValueKey(collection.title),
          data: collection,
        );
      },
    );
  }
}