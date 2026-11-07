import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_sorting.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection/collection_grid_view.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection/collection_list_view.dart';

enum CollectionViewType {
  grid,
  list,
}

class CollectionSection<T> extends StatefulWidget {
  final List<T> collections;

  final String Function(T) getName;
  final int Function(T) getElementCount;
  final CollectionItemData Function(T) buildItem;

  final String collectionTypeName;
  final CollectionSorting initialSorting;
  final CollectionViewType viewType;

  const CollectionSection({
    super.key,
    required this.collections,
    required this.getName,
    required this.getElementCount,
    required this.buildItem,
    required this.collectionTypeName,
    this.initialSorting = CollectionSorting.alphabeticalAscending,
    this.viewType = CollectionViewType.grid,
  });

  @override
  State<CollectionSection<T>> createState() => _CollectionSectionState<T>();
}

class _CollectionSectionState<T> extends State<CollectionSection<T>> {
  late CollectionSorting _sorting;

  @override
  void initState() {
    super.initState();
    _sorting = widget.initialSorting;
  }

  @override
  void didUpdateWidget(covariant CollectionSection<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialSorting != widget.initialSorting) {
      _sorting = widget.initialSorting;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortedCollections = CollectionSorter.sortCollections(widget.collections, _sorting, getName: widget.getName, getElementCount: widget.getElementCount);

    final items = sortedCollections.map(widget.buildItem).toList();

    return SliverMainAxisGroup(
      slivers: [
        if (sortedCollections.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 8.0,
                bottom: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.collectionTypeName,
                    style: theme.textTheme.headlineSmall,
                  ),
                  PopupMenuButton<CollectionSorting>(
                    initialValue: _sorting,
                    onSelected: (sorting) {
                      setState(() {
                        _sorting = sorting;
                      });
                    },
                    icon: Icon(
                      switch (_sorting) {
                        CollectionSorting.alphabeticalAscending || CollectionSorting.alphabeticalDescending => Icons.sort_by_alpha,
                        CollectionSorting.trackCountAscending || CollectionSorting.trackCountDescending => Icons.timer,
                      },
                    ),
                    itemBuilder: (context) => [
                      _sortingItem(CollectionSorting.alphabeticalAscending, 'Name (A-Z)'),
                      _sortingItem(CollectionSorting.alphabeticalDescending, 'Name (Z-A)'),
                      _sortingItem(CollectionSorting.trackCountAscending, 'Track count (ascending)'),
                      _sortingItem(CollectionSorting.trackCountDescending, 'Track count (descending)'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        switch (widget.viewType) {
          CollectionViewType.grid => CollectionGridView(collections: items),
          CollectionViewType.list => CollectionListView(collections: items),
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
          if (_sorting == sorting)
            const Icon(Icons.check, size: 18),
        ],
      ),
    );
  }
}