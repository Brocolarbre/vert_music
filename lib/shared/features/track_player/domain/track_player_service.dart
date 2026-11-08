import 'package:music_player/core/track_loader/domain/track.dart';

abstract class TrackPlayerService {
  Future<void> play(Track track);
  Future<void> pause();
  Future<void> stop();
  Future<void> setPlayProgress(int progress);
  Stream<Duration> get progressStream;
  Stream<void> get completeStream;
  Future<void> dispose();
}