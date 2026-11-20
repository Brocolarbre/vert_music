import 'package:music_player/features/library/loader/domain/track.dart';

enum TrackSorting {
  alphabeticalAscending,
  alphabeticalDescending,
  durationAscending,
  durationDescending,
}

class TrackSorter {
  static List<Track> sortTracks(List<Track> tracks, TrackSorting trackSorting) {
    final sortedTracks = [...tracks];

    switch (trackSorting) {
      case TrackSorting.alphabeticalAscending:
        sortedTracks.sort((a, b) => a.metadata.title.compareTo(b.metadata.title));
        break;
      case TrackSorting.alphabeticalDescending:
        sortedTracks.sort((a, b) => b.metadata.title.compareTo(a.metadata.title));
        break;
      case TrackSorting.durationAscending:
        sortedTracks.sort((a, b) => a.metadata.duration.compareTo(b.metadata.duration));
        break;
      case TrackSorting.durationDescending:
        sortedTracks.sort((a, b) => b.metadata.duration.compareTo(a.metadata.duration));
        break;
    }

    return sortedTracks;
  }
}