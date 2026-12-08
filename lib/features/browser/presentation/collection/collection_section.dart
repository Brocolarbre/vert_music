import 'package:flutter/material.dart';
import 'package:vert_music/features/browser/domain/collection_view_type.dart';
import 'package:vert_music/features/settings/domain/collection_list_item_type.dart';
import 'package:vert_music/features/browser/presentation/item/collection_item_data.dart';
import 'package:vert_music/features/browser/domain/collection_sorting.dart';
import 'package:vert_music/features/browser/presentation/collection/collection_grid_view.dart';
import 'package:vert_music/features/browser/presentation/collection/collection_list_view.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/localization/localization.g.dart';

class CollectionSection<T> extends StatefulWidget {
  final List<T> collections;

  final String Function(T) getName;
  final int Function(T) getElementCount;
  final CollectionItemData Function(T) buildItem;

  final String collectionTypeName;
  final CollectionSorting initialSorting;
  final int initialItemsPerRow;
  final CollectionViewType viewType;
  final CollectionListItemType listItemType;
  
  final ValueChanged<CollectionListItemType>? onListItemTypeChanged;

  const CollectionSection({
    super.key,
    required this.collections,
    required this.getName,
    required this.getElementCount,
    required this.buildItem,
    required this.collectionTypeName,
    this.initialSorting = CollectionSorting.alphabeticalAscending,
    this.initialItemsPerRow = 2,
    this.viewType = CollectionViewType.grid,
    this.listItemType = CollectionListItemType.vertical,
    this.onListItemTypeChanged,    
  });

  @override
  State<CollectionSection<T>> createState() => _CollectionSectionState<T>();
}

class _CollectionSectionState<T> extends State<CollectionSection<T>> {
  late CollectionSorting _sorting;
  late int _itemsPerRow;

  late List<T> _sortedCollections;
  late List<CollectionItemData> _items;

  @override
  void initState() {
    super.initState();

    _sorting = widget.initialSorting;
    _itemsPerRow = widget.initialItemsPerRow;

    _updateCollections();
  }

  @override
  void didUpdateWidget(covariant CollectionSection<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialSorting != widget.initialSorting) {
      _sorting = widget.initialSorting;
      _updateCollections();
    } else if (oldWidget.collections != widget.collections || oldWidget.getName != widget.getName || oldWidget.getElementCount != widget.getElementCount || oldWidget.buildItem != widget.buildItem) {
      _updateCollections();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final theme = Theme.of(context);

    return SliverMainAxisGroup(
      slivers: [
        if (_sortedCollections.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: ApplicationDimensions.spacingMedium,
                right: ApplicationDimensions.spacingSmall,
                bottom: ApplicationDimensions.spacingSmall,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.collectionTypeName,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Row(
                    children: [
                      if (widget.onListItemTypeChanged != null)
                        PopupMenuButton<CollectionListItemType>(
                          initialValue: widget.listItemType,
                          onSelected: widget.onListItemTypeChanged,
                          icon: Icon(
                            switch (widget.listItemType) {
                              CollectionListItemType.horizontal => Icons.keyboard_arrow_right,
                              CollectionListItemType.vertical => Icons.keyboard_arrow_down,
                            },
                          ),
                          itemBuilder: (context) => [
                            _listItemTypeItem(CollectionListItemType.horizontal, t.layoutHorizontal),
                            _listItemTypeItem(CollectionListItemType.vertical, t.layoutVertical),
                          ],
                        ),

                      if (widget.viewType == CollectionViewType.grid)
                        PopupMenuButton<int>(
                          initialValue: _itemsPerRow,
                          onSelected: (itemsPerRow) {
                            setState(() => _itemsPerRow = itemsPerRow);
                          },
                          icon: const Icon(Icons.grid_view_rounded),
                          itemBuilder: (context) => [
                            _itemsPerRowItem(1),
                            _itemsPerRowItem(2),
                            _itemsPerRowItem(3),
                            _itemsPerRowItem(4),
                            _itemsPerRowItem(5),
                            _itemsPerRowItem(6),
                          ],
                        ),

                      PopupMenuButton<CollectionSorting>(
                        initialValue: _sorting,
                        onSelected: (sorting) {
                          setState(() {
                            _sorting = sorting;
                            _updateCollections();
                          });
                        },
                        icon: Icon(
                          switch (_sorting) {
                            CollectionSorting.alphabeticalAscending || CollectionSorting.alphabeticalDescending => Icons.sort_by_alpha,
                            CollectionSorting.trackCountAscending || CollectionSorting.trackCountDescending => Icons.format_list_numbered_rounded,
                          },
                        ),
                        itemBuilder: (context) => [
                          _sortingItem(CollectionSorting.alphabeticalAscending, t.sortingAlphabeticalAscending),
                          _sortingItem(CollectionSorting.alphabeticalDescending, t.sortingAlphabeticalDescending),
                          _sortingItem(CollectionSorting.trackCountAscending, t.sortingTrackCountAscending),
                          _sortingItem(CollectionSorting.trackCountDescending, t.sortingTrackCountDescending),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        switch (widget.viewType) {
          CollectionViewType.grid => CollectionGridView(collections: _items, itemsPerRow: _itemsPerRow, spacing: 0.0),
          CollectionViewType.list => CollectionListView(collections: _items, itemType: widget.listItemType),
        },
      ]
    );
  }

  PopupMenuItem<CollectionSorting> _sortingItem(CollectionSorting sorting, String label) {
    return PopupMenuItem(
      value: sorting,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (sorting == _sorting)
            const Icon(Icons.check_rounded, size: ApplicationDimensions.iconSmall),
        ],
      ),
    );
  }

  PopupMenuItem<int> _itemsPerRowItem(int itemsPerRow) {
    return PopupMenuItem(
      value: itemsPerRow,
      child: Row(
        children: [
          Expanded(child: Text(itemsPerRow.toString())),
          if (itemsPerRow == _itemsPerRow)
            const Icon(Icons.check, size: ApplicationDimensions.iconSmall),
        ],
      ),
    );
  }

  PopupMenuItem<CollectionListItemType> _listItemTypeItem(CollectionListItemType itemType, String label) {
    return PopupMenuItem(
      value: itemType,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (itemType == widget.listItemType)
            const Icon(
              Icons.check,
              size: ApplicationDimensions.iconSmall,
            ),
        ],
      ),
    );
  }

  void _updateCollections() {
    _sortedCollections = CollectionSorter.sortCollections(widget.collections, _sorting, getName: widget.getName, getElementCount: widget.getElementCount);
    _items = _sortedCollections.map(widget.buildItem).toList();
  }
}