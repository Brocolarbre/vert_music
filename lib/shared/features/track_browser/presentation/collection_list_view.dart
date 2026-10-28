import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_grid_item.dart';

class CollectionListView extends StatelessWidget {
  final List<CollectionItemData> collections;

  const CollectionListView({
    super.key,
    required this.collections,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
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