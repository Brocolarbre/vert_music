import 'package:music_player/features/library/loader/domain/track.dart';

enum PlayerProcessingState {
  idle,
  loading,
  buffering,
  ready,
  completed,
}

enum PlayerLoopMode {
  off,
  one,
  all,
}

abstract class PlayerService {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<Duration> get bufferedPositionStream;

  Stream<int?> get currentIndexStream;
  Stream<bool> get playingStream;
  Stream<PlayerProcessingState> get processingStateStream;

  Stream<Exception> get errorStream;

  Future<void> setQueue(List<Track> tracks, {int initialIndex = 0});

  Future<void> play();
  Future<void> pause();
  Future<void> stop();

  Future<void> seek(Duration position);
  Future<void> seekToNext();
  Future<void> seekToPrevious();

  Future<void> setLoopMode(PlayerLoopMode mode);
  Future<void> setShuffleModeEnabled(bool enabled);

  Future<void> dispose();
}