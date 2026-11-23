import 'package:music_player/features/library/loader/domain/track.dart';

class TrackList {
  final List<Track> tracks;

  TrackList(List<Track> tracks)
    : tracks = List.unmodifiable(tracks);

  bool get isEmpty => tracks.isEmpty;
  int get length => tracks.length;
  Track operator [](int index) => tracks[index];
}