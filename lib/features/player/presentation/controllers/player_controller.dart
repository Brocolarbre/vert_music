import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vert_music/features/favorites/presentation/favorites_controller.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/player/domain/track_list.dart';
import 'package:vert_music/features/player/domain/player_service.dart';

class PlayerController extends ChangeNotifier {
  final PlayerService _playerService;
  final FavoritesController _favoritesController;
  final LoaderService _loaderService;

  TrackList _trackList = TrackList([]);
  int _currentIndex = -1;
  Track? _currentTrack;
  int _trackRequestId = 0;

  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);

  bool _isPlaying = false;
  bool _isSeeking = false;

  Duration _duration = Duration.zero;
  Duration _bufferedPosition = Duration.zero;

  int _seekRequestId = 0;
  Duration? _pendingSeekPosition;
  Exception? _error;

  bool _isReplacingQueue = false;
  int _queueRequestId = 0;
  Future<void> _queueOperation = Future.value();

  late final StreamSubscription<Duration> _positionSubscription;
  late final StreamSubscription<Duration?> _durationSubscription;
  late final StreamSubscription<Duration> _bufferSubscription;
  late final StreamSubscription<int?> _indexSubscription;
  late final StreamSubscription<bool> _playingSubscription;
  late final StreamSubscription<PlayerProcessingState> _stateSubscription;
  late final StreamSubscription<Exception> _errorSubscription;

  PlayerProcessingState _processingState = PlayerProcessingState.idle;

  PlayerController(this._playerService, this._favoritesController, this._loaderService) {
    _positionSubscription = _playerService.positionStream.listen((value) {
      if (_isSeeking) return;

      final pendingPosition = _pendingSeekPosition;
       if (pendingPosition != null) {
        final difference = (value - pendingPosition).inMilliseconds.abs();

        if (difference > 1000) return;
        _pendingSeekPosition = null;
      }

      position.value = value;
    });

    _durationSubscription = _playerService.durationStream.listen((value) {
      _duration = value ?? Duration.zero;
      notifyListeners();
    });

    _bufferSubscription = _playerService.bufferedPositionStream.listen((value) {
      _bufferedPosition = value;
      notifyListeners();
    });

    _indexSubscription = _playerService.currentIndexStream.listen((index) {
      if (_isReplacingQueue) return;

      final newIndex = index ?? -1;

      if (newIndex == _currentIndex) return;

      _currentIndex = newIndex;
      _pendingSeekPosition = null;

      position.value = Duration.zero;

      notifyListeners();

      unawaited(_loadCurrentTrack());
    });

    _playingSubscription = _playerService.playingStream.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });

    _stateSubscription = _playerService.processingStateStream.listen((state) {
      _processingState = state;
      notifyListeners();
    });

    _errorSubscription = _playerService.errorStream.listen((error) {
      _error = error;
      notifyListeners();
    });
  }

  TrackList get trackList => _trackList;
  int get currentIndex => _currentIndex;
  Track? get currentTrack => _currentTrack;
  int get playbackProgress => position.value.inMilliseconds;
  bool get isPlaying => _isPlaying;
  bool get isSeeking => _isSeeking;
  bool get isReplacingQueue => _isReplacingQueue;

  String? get currentTrackPath {
    if (_currentIndex < 0 || _currentIndex >= _trackList.length) {
      return null;
    }

    return _trackList[_currentIndex];
  }

  String? get previousTrackPath {
    if (_trackList.isEmpty) return null;

    final index = (_currentIndex - 1 + _trackList.length) % _trackList.length;
    return _trackList[index];
  }

  String? get nextTrackPath {
    if (_trackList.isEmpty) return null;

    final index = (_currentIndex + 1) % _trackList.length;
    return _trackList[index];
  }

  Duration get duration => _duration;
  Duration get bufferedPosition => _bufferedPosition;
  PlayerProcessingState get processingState => _processingState;
  Exception? get error => _error;

  @override
  void dispose() {
    _positionSubscription.cancel();
    _durationSubscription.cancel();
    _bufferSubscription.cancel();
    _indexSubscription.cancel();
    _playingSubscription.cancel();
    _stateSubscription.cancel();
    _errorSubscription.cancel();

    position.dispose();

    unawaited(_playerService.dispose());

    super.dispose();
  }

  Future<void> setTrackList(TrackList trackList, {String? initialTrackPath}) async {
    final requestId = ++_queueRequestId;

    final operation = _queueOperation.then((_) async {
      if (requestId != _queueRequestId) return;

      if (trackList.isEmpty) {
        _isReplacingQueue = true;

        _trackList = trackList;
        _currentIndex = -1;
        _currentTrack = null;
        _trackRequestId++;

        position.value = Duration.zero;
        _duration = Duration.zero;
        _bufferedPosition = Duration.zero;

        notifyListeners();

        try {
          await _playerService.stop();
        } finally {
          _isReplacingQueue = false;
        }

        if (requestId != _queueRequestId) return;
        await _loadCurrentTrack(force: true);
      }

      final initialIndex = initialTrackPath == null ? 0 : trackList.paths.indexOf(initialTrackPath);

      if (initialIndex < 0 || initialIndex >= trackList.length) {
        throw ArgumentError('Selected track does not belong to this track list.');
      }

      _isReplacingQueue = true;

      _trackList = trackList;
      _currentIndex = initialIndex;
      _trackRequestId++;

      position.value = Duration.zero;
      _duration = Duration.zero;
      _bufferedPosition = Duration.zero;

      notifyListeners();

      try {
        await _playerService.setQueue(trackList.paths, initialIndex: initialIndex);
      } finally {
        _isReplacingQueue = false;
      }

      if (requestId != _queueRequestId) return;
      await _loadCurrentTrack(force: true);
    });

    _queueOperation = operation.catchError((Object error) {
      debugPrint('Queue operation failed: $error');
    });

    return operation;
  }

  Future<void> play() async {
    if (currentTrackPath == null) return;

    await _playerService.play();
  }

  Future<void> pause() async {
    await _playerService.pause();
  }

  Future<void> stop() async {
    await _playerService.stop();

    _currentIndex = -1;
    position.value = Duration.zero;

    _duration = Duration.zero;
    _bufferedPosition = Duration.zero;

    _currentTrack = null;
    _trackRequestId++;

    notifyListeners();
  }

  Future<void> seek(Duration newPosition) async {
    final requestId = ++_seekRequestId;

    _isSeeking = true;
    _pendingSeekPosition = newPosition;

    position.value = newPosition;

    try {
      await _playerService.seek(newPosition);
    } catch (_) {
      if (requestId == _seekRequestId) {
        _pendingSeekPosition = null;
      }

      rethrow;
    } finally {
      if (requestId == _seekRequestId) {
        _isSeeking = false;
      }
    }
  }

  Future<void> playNextTrack() async {
    if (currentTrackPath == null) return;

    await _playerService.seekToNext();
  }

  Future<void> playPreviousTrack() async {
    if (currentTrackPath == null) return;

    if (position.value >= const Duration(seconds: 5)) {
      await seek(Duration.zero);
      return;
    }

    await _playerService.seekToPrevious();
  }

  Future<void> skipToPreviousTrack() async {
    if (currentTrackPath == null) return;

    await _playerService.seekToPrevious();
  }

  void updatePlaybackProgress(int progress) {
    position.value = Duration(milliseconds: progress);
  }

  void startSeeking() {
    _isSeeking = true;
  }

  Future<void> setShuffleModeEnabled(bool enabled) {
    return _playerService.setShuffleModeEnabled(enabled);
  }

  Future<void> setLoopMode(PlayerLoopMode mode) {
    return _playerService.setLoopMode(mode);
  }

  Future<void> toggleFavorite() async {
    final path = currentTrackPath;

    if (path == null) return;

    await _favoritesController.toggleFavorite(path);

    notifyListeners();
  }

  Future<void> _loadCurrentTrack({bool force = false}) async {
    final path = currentTrackPath;

    if (path == null) {
      _trackRequestId++;
      _currentTrack = null;
      notifyListeners();
      return;
    }

    if (!force && _currentTrack?.path == path) return;

    final requestId = ++_trackRequestId;

    try {
      final tracks = await _loaderService.loadTracks({path});

      if (requestId != _trackRequestId) return;

      final loadedTrack = tracks.single;
      if (loadedTrack.path != path) return;

      _currentTrack = loadedTrack;

      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('Failed to load track "$path": $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}