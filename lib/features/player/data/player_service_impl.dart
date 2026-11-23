import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/player/domain/player_service.dart';

class PlayerServiceImpl implements PlayerService {
  final player = AudioPlayer();

  @override
  Stream<Duration> get positionStream => player.positionStream;

  @override
  Stream<Duration?> get durationStream => player.durationStream;

  @override
  Stream<Duration> get bufferedPositionStream => player.bufferedPositionStream;

  @override
  Stream<int?> get currentIndexStream => player.currentIndexStream;

  @override
  Stream<bool> get playingStream => player.playingStream;

  @override
  Stream<PlayerProcessingState> get processingStateStream => player.processingStateStream.map(_mapProcessingState);

  @override
  Stream<PlayerException> get errorStream => player.errorStream;

  @override
  Future<void> setQueue(List<Track> tracks, {int initialIndex = 0}) async {
    if (tracks.isEmpty) {
      await stop();
      return;
    }

    if (initialIndex < 0 || initialIndex >= tracks.length) {
      throw RangeError.index(initialIndex, tracks);
    }

    final sources = tracks.map((track) {
      return AudioSource.file(track.path, tag: track.path);
    }).toList();

    await player.setAudioSources(
      sources,
      preload: true,
      initialIndex: initialIndex,
      initialPosition: Duration.zero,
    );

    await player.setLoopMode(LoopMode.all);
  }

  @override
  Future<void> play() async {
    unawaited(player.play());
  }

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> stop() => player.stop();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> seekToNext() async {
    await player.seekToNext();
  }

  @override
  Future<void> seekToPrevious() async {
    await player.seekToPrevious();
  }

  @override
  Future<void> setLoopMode(PlayerLoopMode mode) {
    return player.setLoopMode(switch (mode) {
      PlayerLoopMode.off => LoopMode.off,
      PlayerLoopMode.one => LoopMode.one,
      PlayerLoopMode.all => LoopMode.all,
    });
  }

  @override
  Future<void> setShuffleModeEnabled(bool enabled) => player.setShuffleModeEnabled(enabled);

  @override
  Future<void> dispose() => player.dispose();

  PlayerProcessingState _mapProcessingState(ProcessingState state) {
    return switch (state) {
      ProcessingState.idle => PlayerProcessingState.idle,
      ProcessingState.loading => PlayerProcessingState.loading,
      ProcessingState.buffering => PlayerProcessingState.buffering,
      ProcessingState.ready => PlayerProcessingState.ready,
      ProcessingState.completed => PlayerProcessingState.completed,
    };
  }
}