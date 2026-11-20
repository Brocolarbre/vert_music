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
    final sortedCollections = [...collections];

    switch (collectionSorting) {
      case CollectionSorting.alphabeticalAscending:
        sortedCollections.sort((a, b) => getName(a).compareTo(getName(b)));
        break;
      case CollectionSorting.alphabeticalDescending:
        sortedCollections.sort((a, b) => getName(b).compareTo(getName(a)));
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
}