import 'package:flutter/material.dart';

class InfiniteScrollHandler {
  final ScrollController scrollController;

  final bool Function() isLoading;
  final bool Function() hasMore;
  final Object? Function() error;
  final Future<void> Function() loadNextBatch;

  final double preloadThreshold;
  final double minimumScrollExtent;

  bool _isFillingViewport = false;
  bool _disposed = false;

  InfiniteScrollHandler({
    required this.isLoading,
    required this.hasMore,
    required this.error,
    required this.loadNextBatch,
    this.preloadThreshold = 200,
    this.minimumScrollExtent = 200,
  }) : scrollController = ScrollController() {
    scrollController.addListener(_onScroll);
  }

  void dispose() {
    _disposed = true;
    scrollController.dispose();
  }

  Future<void> loadUntilScrollable() async {
    if (_isFillingViewport) return;

    _isFillingViewport = true;

    try {
      while (!_disposed) {
        await WidgetsBinding.instance.endOfFrame;

        if (_disposed) return;
        if (error() != null) return;
        if (isLoading()) continue;
        if (!hasMore()) return;
        if (!scrollController.hasClients) return;
        if (scrollController.position.maxScrollExtent >= minimumScrollExtent) return;

        await loadNextBatch();
      }
    } finally {
      _isFillingViewport = false;
    }
  }

  void _onScroll() {
    if (_disposed || !scrollController.hasClients) return;
    if (error() != null || isLoading() || !hasMore()) return;

    final position = scrollController.position;

    if (position.pixels >= position.maxScrollExtent - preloadThreshold) {
      loadNextBatch();
    }
  }
}