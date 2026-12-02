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
    if (sorting == TrackSorting.custom) return paths.toList();

    int byTitle(String a, String b) => metadata[a]!.title.compareTo(metadata[b]!.title);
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