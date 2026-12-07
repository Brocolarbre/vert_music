import 'package:vert_music/core/utils/sort_key.dart';
import 'package:vert_music/features/library/metadata/domain/metadata.dart';

enum TrackSorting {
  alphabeticalAscending,
  alphabeticalDescending,
  durationAscending,
  durationDescending,
  custom,
}

class TrackSorter {
  static List<String> sortPaths(Iterable<String> paths, Map<String, Metadata> metadata, TrackSorting sorting) {
    final list = paths.toList();
    if (sorting == TrackSorting.custom) return list;

    final isAlphabetical = sorting == TrackSorting.alphabeticalAscending || sorting == TrackSorting.alphabeticalDescending;

    final titleKeys = isAlphabetical ? {for (final path in list) path: SortKey.of(metadata[path]!.title)} : const <String, String>{};

    int byTitle(String a, String b) => titleKeys[a]!.compareTo(titleKeys[b]!);
    int byDuration(String a, String b) => metadata[a]!.duration.compareTo(metadata[b]!.duration);

    final int Function(String, String) compare = switch (sorting) {
      TrackSorting.alphabeticalAscending => byTitle,
      TrackSorting.alphabeticalDescending => (a, b) => byTitle(b, a),
      TrackSorting.durationAscending => byDuration,
      TrackSorting.durationDescending => (a, b) => byDuration(b, a),
      TrackSorting.custom => (a, b) => 0,
    };

    return paths.toList()..sort((a, b) {
      final result = compare(a, b);
      return result != 0 ? result : a.compareTo(b);
    });
  }
}