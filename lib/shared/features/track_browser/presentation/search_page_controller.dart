import 'dart:async';

import 'package:flutter/material.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/track_batch_loader.dart';
import 'package:path/path.dart' as p;

class SearchPageController extends ChangeNotifier {
  static const Duration debounceDuration = Duration(milliseconds: 100);

  final TrackLoader trackLoader;
  final SettingsServiceController settingsServiceController;

  final Set<String> allTrackPaths;

  TrackBatchLoader? _batchLoader;

  String _query = '';
  Set<String> _matchingPaths = {};

  bool _disposed = false;

  Timer? _debounceTimer;

  SearchPageController({
    required this.trackLoader,
    required this.settingsServiceController,
    required Set<String> trackPaths,
  }) : allTrackPaths = Set.unmodifiable(trackPaths);

  String get query => _query;
  List<String> get matchingPaths => List.unmodifiable(_matchingPaths);
  List<Track> get tracks => _batchLoader?.tracks ?? const [];
  bool get isLoading => _batchLoader?.isLoading ?? false;
  bool get hasMore => _batchLoader?.hasMore ?? false;
  Object? get error => _batchLoader?.error;
  bool get hasResults => _matchingPaths.isNotEmpty;

  @override
  void dispose() {
    _disposed = true;

    _debounceTimer?.cancel();
    _debounceTimer = null;

    _replaceBatchLoader(null);

    super.dispose();
  }

  Future<void> search(String query) async {
    if (_disposed) return;

    _query = query;

    _debounceTimer?.cancel();

    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      _matchingPaths = {};
      _replaceBatchLoader(null);
      notifyListeners();
      return;
    }

    _debounceTimer = Timer(debounceDuration, () {
      _performSearch(normalizedQuery);
    });

    notifyListeners();
  }

  Future<void> loadNextBatch() async {
    if (_disposed || !hasMore || isLoading) return;

    await _batchLoader?.loadNextBatch();
  }

  Future<void> _performSearch(String query) async {
    if (_disposed) return;

    _matchingPaths = allTrackPaths.where((path) {
      final filename = p.basenameWithoutExtension(path).toLowerCase();
      return filename.contains(query);
    }).toSet();

    final batchLoader = TrackBatchLoader(
      tracksToLoad: _matchingPaths.toList()..sort(),
      batchSize: settingsServiceController.settings.loadBatchSize,
      trackLoader: trackLoader,
    );

    _replaceBatchLoader(batchLoader);

    notifyListeners();

    await batchLoader.loadNextBatch();
  }

  void _onBatchLoaderChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _replaceBatchLoader(TrackBatchLoader? loader) {
    final previous = _batchLoader;

    previous?.removeListener(_onBatchLoaderChanged);
    _batchLoader = loader;

    previous?.dispose();
    loader?.addListener(_onBatchLoaderChanged);
  }
}