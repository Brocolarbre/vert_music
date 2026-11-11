import 'dart:io';

import 'package:flutter/material.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:provider/provider.dart';

class TrackArtwork extends StatefulWidget {
  final String track;
  final double size;

  const TrackArtwork({
    super.key,
    required this.track,
    required this.size,
  });

  @override
  State<TrackArtwork> createState() => _TrackArtworkState();
}

class _TrackArtworkState extends State<TrackArtwork> {
  String? _imagePath;
  bool _isLoading = true;

  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadArtwork();
  }

  @override
  void didUpdateWidget(covariant TrackArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.track != widget.track) {
      _loadArtwork();
    }
  }

  Future<void> _loadArtwork() async {
    final requestId = ++_requestId;

    setState(() {
      _isLoading = true;
      _imagePath = null;
    });

    try {
      final path = await context.read<TrackMetadataService>().getTrackArtworkPath(widget.track);

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _imagePath = path;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _imagePath = null;
        _isLoading = false;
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

    if (_isLoading || _imagePath == null) {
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
      fit: BoxFit.cover,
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