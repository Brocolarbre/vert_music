import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/metadata/domain/metadata_repository.dart';
import 'package:music_player/features/player/domain/player_service.dart';
import 'package:music_player/features/player/presentation/controllers/player_controller.dart';

class AudioHandler extends BaseAudioHandler {
  final PlayerController playerController;
  final MetadataRepository metadataRepository;

  String? _lastTrack;
  Duration? _lastDuration;
  bool? _lastPlaying;

  int _artworkRequestId = 0;
  
  DateTime _lastPositionUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  static Future<AudioHandler> initialize(PlayerController controller, MetadataRepository metadataRepository) {
    return AudioService.init(
      builder: () => AudioHandler(controller, metadataRepository),
      config: AudioServiceConfig(
        androidNotificationChannelId: 'music_player',
        androidNotificationChannelName: 'Music player',
        androidNotificationOngoing: true,
      ),
    );
  }

  AudioHandler(this.playerController, this.metadataRepository) {
    playerController.addListener(_onControllerUpdated);
    playerController.position.addListener(_onPositionUpdated);

    _onControllerUpdated();
  }

  void dispose() {
    playerController.removeListener(_onControllerUpdated);
    playerController.position.removeListener(_onPositionUpdated);
  }

  @override
  Future<void> play() {
    return playerController.play();
  }

  @override
  Future<void> pause() {
    return playerController.pause();
  }

  @override
  Future<void> stop() async {
    await playerController.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await playerController.seek(position);
    return _updatePlaybackState(force: true);
  }

  @override
  Future<void> skipToPrevious() async {
    await playerController.playPreviousTrack();
    return _updatePlaybackState(force: true);
  }

  @override
  Future<void> skipToNext() async {
    await playerController.playNextTrack();
    return _updatePlaybackState(force: true);
  }

  @override
  Future<void> onTaskRemoved() {
    return stop();
  }

  void _onControllerUpdated() {
    final track = playerController.currentTrack;
    final trackChanged = track?.path != _lastTrack;
    final durationChanged = playerController.duration != _lastDuration;
    final playingChanged = playerController.isPlaying != _lastPlaying;

    if (trackChanged) {
      _lastTrack = track?.path;

      if (track == null) {
        _artworkRequestId++;
        mediaItem.add(null);
      } else {
        _updateMediaItem(track);
      }
    }

    if (durationChanged) {
      _lastDuration = playerController.duration;

      if (track != null) {
        _updateDuration();
      }
    }

    _lastPlaying = playerController.isPlaying;

    _updatePlaybackState(force: trackChanged || durationChanged || playingChanged);   
  }

  void _onPositionUpdated() {
    _updatePlaybackState();
  }

  Future<void> _updateMediaItem(Track track) async {
    final trackPath = track.path;
    final requestId = ++_artworkRequestId;

    String? artworkPath;

    try {
      artworkPath = await metadataRepository.getArtworkPath(trackPath);
    } catch (error, stackTrace) {
      debugPrint('Failed to load media artwork: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    if (requestId != _artworkRequestId) return;
    if (playerController.currentTrack?.path != trackPath) return;

    String? placeholderPath;

    if (artworkPath == null) {
      try {
        placeholderPath = await metadataRepository.getPlaceholderArtworkPath();
      } catch (error, stackTrace) {
        debugPrint('Failed to load placeholder artwork: $error');
        debugPrintStack(stackTrace: stackTrace);
      }

      if (requestId != _artworkRequestId) return;
      if (playerController.currentTrack?.path != trackPath) return;
    }
    
    mediaItem.add(MediaItem(
      id: trackPath,
      title: track.metadata.title,
      duration: playerController.duration,
      artUri: artworkPath != null
        ? Uri.file(artworkPath)
        : placeholderPath != null
          ? Uri.file(placeholderPath)
          : null,
    ));
  }

  void _updateDuration() {
    final current = mediaItem.value;

    if (current == null) return;

    mediaItem.add(current.copyWith(
      duration: playerController.duration,
    ));
  }

  void _updatePlaybackState({bool force = false}) {
    final now = DateTime.now();
    if (!force && now.difference(_lastPositionUpdate).inMilliseconds < 1000) return;

    _lastPositionUpdate = now;

    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        playerController.isPlaying ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: switch (playerController.processingState) {
        PlayerProcessingState.idle => AudioProcessingState.idle,
        PlayerProcessingState.loading => AudioProcessingState.loading,
        PlayerProcessingState.buffering => AudioProcessingState.buffering,
        PlayerProcessingState.ready => AudioProcessingState.ready,
        PlayerProcessingState.completed => AudioProcessingState.completed,
      },
      playing: playerController.isPlaying,
      updatePosition: playerController.position.value,
      bufferedPosition: playerController.bufferedPosition,
      speed: 1.0,
      updateTime: DateTime.now(),
    ));
  }
}