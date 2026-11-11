import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/domain/track_sorting.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class TrackSelector extends StatefulWidget {
  final String path;
  final Set<String> initiallySelectedTracks;
  final ValueChanged<Set<String>>? onConfirm;
  final VoidCallback? onCancel;
  final ValueChanged<String>? onToggle;
  final TrackBrowserMode trackBrowserMode;
  final TrackSorting trackSorting;

  const TrackSelector({
    super.key,
    required this.path,
    required this.initiallySelectedTracks,
    this.onConfirm,
    this.onCancel,
    this.onToggle,
    this.trackBrowserMode = TrackBrowserMode.folders,
    this.trackSorting = TrackSorting.alphabeticalAscending,
  });

  @override
  State<TrackSelector> createState() => _TrackSelectorState();
}

class _TrackSelectorState extends State<TrackSelector> {
  late final Set<String> _selectedTracks;

  @override
  void initState() {
    super.initState();
    _selectedTracks = widget.initiallySelectedTracks.toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: TrackBrowser(
            path: widget.path,
            mode: widget.trackBrowserMode,
            isSelectionEnabled: true,
            selectedTrackPaths: _selectedTracks,
            onSelectionChanged: _toggleTrack,
          ),
        ),
        if (widget.onConfirm != null || widget.onCancel != null)
          Padding(
            padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    child: const Text('Cancel'),
                  ),
                ),
                SizedBox(width: ApplicationDimensions.spacingMedium),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      widget.onConfirm?.call(_selectedTracks.toSet());
                    },
                    child: const Text('Confirm'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _toggleTrack(String path) {
    setState(() {
      if (!_selectedTracks.remove(path)) {
        _selectedTracks.add(path);
      }
    });

    widget.onToggle?.call(path);
  }
}