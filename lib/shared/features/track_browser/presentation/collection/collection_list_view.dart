import 'package:flutter/material.dart';
import 'package:music_player/core/settings/domain/collection_list_item_type.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/horizontal_item.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/vertical_item.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class CollectionListView extends StatelessWidget {
  final List<CollectionItemData> collections;
  final CollectionListItemType itemType;

  const CollectionListView({
    super.key,
    required this.collections,
    required this.itemType,
  });

  @override
  Widget build(BuildContext context) {
    const double itemWidth = 120.0;
    const double descriptionHeight = 48.0;

    if (itemType == CollectionListItemType.vertical) {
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
    } else {
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final collection = collections[index];

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingSmall),
              child: HorizontalItem(
                key: ValueKey(collection.title),
                data: collection,
                cardSize: 64.0,
              ),
            );
          },
          childCount: collections.length,
        ),
      );
    }
  }
}