import 'package:flutter/material.dart';
import 'package:music_player/features/browser/domain/track_browser_mode.dart';
import 'package:music_player/features/browser/domain/track_sorting.dart';
import 'package:music_player/features/browser/presentation/browser.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';

class TrackSelector extends StatefulWidget {
  final String path;
  final Set<String> initiallySelectedTracks;
  final ValueChanged<Set<String>>? onConfirm;
  final VoidCallback? onCancel;
  final ValueChanged<String>? onToggle;
  final BrowserMode browserMode;
  final TrackSorting trackSorting;

  const TrackSelector({
    super.key,
    required this.path,
    required this.initiallySelectedTracks,
    this.onConfirm,
    this.onCancel,
    this.onToggle,
    this.browserMode = BrowserMode.folders,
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
    final t = Translations.of(context);
    
    return Column(
      children: [
        Expanded(
          child: Browser(
            path: widget.path,
            mode: widget.browserMode,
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
                    child: Text(t.cancel),
                  ),
                ),
                SizedBox(width: ApplicationDimensions.spacingMedium),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      widget.onConfirm?.call(_selectedTracks.toSet());
                    },
                    child: Text(t.confirm),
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