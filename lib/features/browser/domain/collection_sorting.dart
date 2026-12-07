import 'package:vert_music/core/utils/sort_key.dart';

enum CollectionSorting {
  alphabeticalAscending,
  alphabeticalDescending,
  trackCountAscending,
  trackCountDescending,
}

class CollectionSorter {
  static List<T> sortCollections<T>(List<T> collections, CollectionSorting collectionSorting, {
    required String Function(T) getName,
    required int Function(T) getElementCount,
  }) {
    var sortedCollections = [...collections];

    switch (collectionSorting) {
      case CollectionSorting.alphabeticalAscending:
        sortedCollections = _sortByName(sortedCollections, getName, descending: false);
        break;
      case CollectionSorting.alphabeticalDescending:
      sortedCollections = _sortByName(sortedCollections, getName, descending: true);
        break;
      case CollectionSorting.trackCountAscending:
        sortedCollections.sort((a, b) => getElementCount(a).compareTo(getElementCount(b)));
        break;
      case CollectionSorting.trackCountDescending:
        sortedCollections.sort((a, b) => getElementCount(b).compareTo(getElementCount(a)));
        break;
    }

    return sortedCollections;
  }

  static List<T> _sortByName<T>(List<T> items, String Function(T) getName, {bool descending = false}) {
    final keyed = [for (final item in items) (SortKey.of(getName(item)), item)];
    keyed.sort((a, b) => descending ? b.$1.compareTo(a.$1) : a.$1.compareTo(b.$1));

    return [for (final entry in keyed) entry.$2];
  }
}