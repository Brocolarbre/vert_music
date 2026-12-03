import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/player/presentation/artwork/artwork_memory_cache.dart';
import 'package:provider/provider.dart';

class Artwork extends StatefulWidget {
  final String track;
  final double size;
  final double? decodeSize;

  const Artwork({
    super.key,
    required this.track,
    required this.size,
    this.decodeSize,
  });

  @override
  State<Artwork> createState() => _ArtworkState();
}

class _ArtworkState extends State<Artwork> {
  static final ArtworkMemoryCache _memoryCache = ArtworkMemoryCache(capacity: 100);

  String? _imagePath;

  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadArtwork();
  }

  @override
  void didUpdateWidget(covariant Artwork oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.track != widget.track) {
      _loadArtwork();
    }
  }

  Future<void> _loadArtwork() async {
    final requestId = ++_requestId;
    final track = widget.track;

    if (_memoryCache.contains(track)) {
      final cachedPath = _memoryCache.get(track);

      if (cachedPath == null) return;

      if (File(cachedPath).existsSync()) {
        if (!mounted || requestId != _requestId) return;

        setState(() {
          _imagePath = cachedPath;
        });

        return;
      }

      _memoryCache.set(track, null);
    }

    try {
      final path = await context.read<MetadataRepository>().getArtworkPath(track);
      if (!mounted || requestId != _requestId) return;

      _memoryCache.set(track, path);

      setState(() {
        _imagePath = path;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;

      _memoryCache.set(track, null);

      setState(() {
        _imagePath = null;
      });
    }
  }

  @override
  void dispose() {
    _requestId++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_imagePath == null) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: _buildPlaceholder(context),
      );
    }

    return Image.file(
      File(_imagePath!),
      key: ValueKey('$_imagePath'),
      width: widget.size,
      height: widget.size,
      cacheWidth: ((widget.decodeSize ?? widget.size) * MediaQuery.devicePixelRatioOf(context)).round(),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(context),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Icon(
        Icons.music_note,
        size: widget.size / 3.0,
        color: Colors.white,
      ),
    );
  }
}