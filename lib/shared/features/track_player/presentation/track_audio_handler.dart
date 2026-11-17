import 'package:audio_service/audio_service.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';

class TrackAudioHandler extends BaseAudioHandler {
  final TrackPlayerController controller;
  final TrackMetadataService metadataService;

  String? _lastTrack;
  Duration? _lastDuration;

  static Future<TrackAudioHandler> initialize(TrackPlayerController controller, TrackMetadataService metadataService) {
    return AudioService.init(
      builder: () => TrackAudioHandler(controller, metadataService),
      config: AudioServiceConfig(
        androidNotificationChannelId: 'music_player',
        androidNotificationChannelName: 'Music player',
        androidNotificationOngoing: true,
      ),
    );
  }

  TrackAudioHandler(this.controller, this.metadataService) {
    controller.addListener(_onControllerUpdated);
    _onControllerUpdated();
  }

  void dispose() {
    controller.removeListener(_onControllerUpdated);
  }

  @override
  Future<void> play() {
    return controller.play();
  }

  @override
  Future<void> pause() {
    return controller.pause();
  }

  @override
  Future<void> stop() async {
    await controller.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) {
    return controller.seek(position);
  }

  @override
  Future<void> skipToPrevious() {
    return controller.previousTrack();
  }

  @override
  Future<void> skipToNext() {
    return controller.nextTrack();
  }

  @override
  Future<void> onTaskRemoved() {
    return stop();
  }

  void _onControllerUpdated() {
    final track = controller.currentTrack;

    if (track?.path != _lastTrack) {
      _lastTrack = track?.path;

      if (track == null) {
        mediaItem.add(null);
      } else {
        _updateMediaItem(track);
      }
    }

    if (controller.duration != _lastDuration) {
      _lastDuration = controller.duration;

      if (track != null) {
        _updateDuration();
      }
    }

    _updatePlaybackState();   
  }

  Future<void> _updateMediaItem(Track track) async {
    final trackPath = track.path;

    String? artworkPath;

    try {
      artworkPath = await metadataService.getTrackArtworkPath(trackPath);
    } catch (_) {
      artworkPath = null;
    }

    if (controller.currentTrack?.path != trackPath) return;
    
    mediaItem.add(MediaItem(
      id: trackPath,
      title: track.metadata.title,
      duration: controller.duration,
      artUri: artworkPath != null ? Uri.file(artworkPath) : null,
    ));
  }

  void _updateDuration() {
    final current = mediaItem.value;

    if (current == null) return;

    mediaItem.add(current.copyWith(
      duration: controller.duration,
    ));
  }

  Future<void> _updatePlaybackState() async {
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        controller.isPlaying ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: controller.currentTrack == null ? AudioProcessingState.idle : AudioProcessingState.ready,
      playing: controller.isPlaying,
      updatePosition: Duration(milliseconds: controller.playProgress),
      bufferedPosition: Duration.zero,
      speed: 1.0,
      updateTime: DateTime.now(),
    ));
  }
}