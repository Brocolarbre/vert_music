import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/application/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';

class SelectTracksPage extends StatefulWidget {
  final String path;
  final Set<String> initiallySelectedTrackPaths;
  final String title;

  const SelectTracksPage({
    super.key,
    required this.path,
    required this.initiallySelectedTrackPaths,
    this.title = 'Select tracks',
  });

  @override
  State<SelectTracksPage> createState() => _SelectTracksPageState();
}

class _SelectTracksPageState extends State<SelectTracksPage> {
  late final Set<String> _selectedTrackPaths;

  @override
  void initState() {
    super.initState();

    _selectedTrackPaths = widget.initiallySelectedTrackPaths.toSet();
  }

  void _toggleTrack(String path) {
    setState(() {
      if (!_selectedTrackPaths.remove(path)) {
        _selectedTrackPaths.add(path);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: TrackBrowser(
                path: widget.path,
                mode: TrackBrowserMode.folders,
                selectionMode: true,
                selectedTrackPaths: _selectedTrackPaths,
                onSelectionChanged: _toggleTrack,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('Cancel'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop(_selectedTrackPaths.toSet());
                      },
                      child: const Text('Confirm'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}