import 'package:music_player/core/track_loader/domain/track.dart';

abstract class TrackPlayerService {
  Stream<Duration> get progressStream;
  Stream<Duration> get durationStream;
  Stream<void> get completeStream;

  Future<void> play(Track track);
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);

  Future<void> dispose();
}