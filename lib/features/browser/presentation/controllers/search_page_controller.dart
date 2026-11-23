import 'dart:async';

import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:path/path.dart' as p;

class SearchPageController extends ChangeNotifier {
  static const Duration debounceDuration = Duration(milliseconds: 100);

  final Set<String> allTrackPaths;
  late final PagedTrackListController pagedTrackListController;

  Set<String> _matchingPaths = {};

  bool _disposed  = false;
  Timer? _debounceTimer;

  SearchPageController({
    required LoaderService loaderService,
    required SettingsController settingsController,
    required Set<String> trackPaths,
  }) : allTrackPaths = Set.unmodifiable(trackPaths) {
    pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      batchSize: settingsController.settings.loadBatchSize,
    );
  }

  List<Track> get tracks => pagedTrackListController.tracks;
  bool get isLoading => pagedTrackListController.isLoading;
  bool get hasMore => pagedTrackListController.hasMore;
  Object? get error => pagedTrackListController.error;
  bool get hasResults => _matchingPaths.isNotEmpty;

  @override
  void dispose() {
    _disposed = true;

    _debounceTimer?.cancel();
    pagedTrackListController.dispose();

    super.dispose();
  }

  Future<void> search(String query) async {
    if (_disposed) return;

    _debounceTimer?.cancel();

    final trimmedQuery = query.trim().toLowerCase();

    if (trimmedQuery.isEmpty) {
      _matchingPaths = {};
      notifyListeners();
      return;
    }

    _debounceTimer = Timer(debounceDuration, () {
      _performSearch(trimmedQuery);
    });

    notifyListeners();
  }

  Future<void> _performSearch(String query) async {
    if (_disposed) return;

    _matchingPaths = allTrackPaths.where((path) {
      final filename = p.basenameWithoutExtension(path).toLowerCase();
      return filename.contains(query);
    }).toSet();

    await pagedTrackListController.load(_matchingPaths);

    if (!_disposed) {
      notifyListeners();
    }
  }
}