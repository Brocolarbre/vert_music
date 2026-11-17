import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/shared/features/track_player/domain/track_player_service.dart';
import 'package:audioplayers/audioplayers.dart';

class TrackPlayerServiceImpl implements TrackPlayerService {
  final player = AudioPlayer();

  int _playRequestId = 0;
  String? _loadedTrackPath;

  @override
  Stream<Duration> get progressStream => player.onPositionChanged;

  @override
  Stream<Duration> get durationStream => player.onDurationChanged;

  @override
  Stream<void> get completeStream => player.onPlayerComplete;

  @override
  Future<void> play(Track track) async {
    final requestId = ++_playRequestId;

    if (_loadedTrackPath != track.path) {
      await player.stop();

      if (requestId != _playRequestId) {
        return;
      }

      await player.setSource(DeviceFileSource(track.path));
      _loadedTrackPath = track.path;
    }

    if (requestId != _playRequestId) {
      return;
    }

    await player.resume();
  }

  @override
  Future<void> pause() async {
    ++_playRequestId;
    await player.pause();
  }

  @override
  Future<void> stop() async {
    ++_playRequestId;
    await player.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await player.seek(position);
  }

  @override
  Future<void> dispose() async {
    ++_playRequestId;
    await player.dispose();
  }
}