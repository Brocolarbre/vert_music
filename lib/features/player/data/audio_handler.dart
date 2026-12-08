import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/player/domain/player_service.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';

class AudioHandler extends BaseAudioHandler {
  static const Duration _multiClickThreshold = Duration(milliseconds: 150);

  final PlayerController playerController;
  final MetadataRepository metadataRepository;

  String? _lastTrack;
  Duration? _lastDuration;
  bool? _lastPlaying;

  int _artworkRequestId = 0;
  
  DateTime _lastPositionUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  Timer? _mediaButtonTimer;
  int _mediaButtonClickCount = 0;

  static Future<AudioHandler> initialize(PlayerController controller, MetadataRepository metadataRepository) {
    return AudioService.init(
      builder: () => AudioHandler(controller, metadataRepository),
      config: AudioServiceConfig(
        androidNotificationChannelId: 'vert_music',
        androidNotificationChannelName: 'Vert Music',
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
    _mediaButtonTimer?.cancel();

    playerController.removeListener(_onControllerUpdated);
    playerController.position.removeListener(_onPositionUpdated);
  }

  @override
  Future<void> play() async {
    _handleMediaButtonClick();
  }

  @override
  Future<void> pause() async {
    _handleMediaButtonClick();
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

  void _handleMediaButtonClick() {
    _mediaButtonClickCount++;

    _mediaButtonTimer?.cancel();
    _mediaButtonTimer = Timer(_multiClickThreshold, () {
      final clickCount = _mediaButtonClickCount;

      _mediaButtonClickCount = 0;
      _mediaButtonTimer = null;

      switch (clickCount) {
        case 1:
          if (playerController.isPlaying) {
            playerController.pause();
          } else {
            playerController.play();
          }
          break;
        case 2:
          playerController.playNextTrack();
          break;
        case 3:
          playerController.playPreviousTrack();
          break;
      }
    });
  }
}