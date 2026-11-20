import 'package:music_player/features/library/loader/domain/track.dart';

abstract class PlayerService {
  Stream<Duration> get progressStream;
  Stream<Duration> get durationStream;
  Stream<void> get completeStream;

  Future<void> play(Track track);
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);

  Future<void> dispose();
}