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
  late Future<String?> _artworkFuture;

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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _artworkFuture,
      builder: (context, snapshot) {
        final imagePath = snapshot.data;

        if (snapshot.connectionState != ConnectionState.done || imagePath == null) {
          return _placeholder();
        }

        return Image.file(
          File(imagePath),
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _placeholder();
          },
        );
      },
    );
  }

  Widget _placeholder() {
    return Image.asset(
      'assets/images/music_notes.png',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.cover,
    );
  }

  void _loadArtwork() {
    _artworkFuture = context.read<TrackMetadataService>().getTrackArtworkPath(widget.track);
  }  
}