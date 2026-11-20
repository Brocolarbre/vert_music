import 'package:flutter/material.dart';
import 'package:music_player/features/library/loader/domain/track.dart';

class TrackMenuAction {
  final String label;
  final IconData? icon;
  final VoidCallback onSelected;

  const TrackMenuAction({
    required this.label,
    this.icon,
    required this.onSelected,
  });

}

typedef TrackMenuBuilder = List<TrackMenuAction> Function(Track track);