import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/vertical_item.dart';

class CollectionListView extends StatelessWidget {
  final List<CollectionItemData> collections;

  const CollectionListView({
    super.key,
    required this.collections,
  });

  @override
  Widget build(BuildContext context) {
    const double itemWidth = 120.0;
    const double descriptionHeight = 48.0;

    return SliverToBoxAdapter(
      child: SizedBox(
        height: itemWidth + descriptionHeight,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: collections.length,
          itemBuilder: (context, index) {
            final collection = collections[index];
        
            return SizedBox(
              width: itemWidth,
              child: VerticalItem(
                key: ValueKey(collection.title),
                data: collection,
              ),
            );
          },
        ),
      ),
    );
  }
}