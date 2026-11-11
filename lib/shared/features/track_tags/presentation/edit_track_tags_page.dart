import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/shared/widgets/tag/tag_selection_view.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class EditTrackTagsPage extends StatefulWidget {
  final Track track;

  const EditTrackTagsPage({
    super.key,
    required this.track,
  });

  @override
  State<EditTrackTagsPage> createState() => _EditTrackTagsPageState();
}

class _EditTrackTagsPageState extends State<EditTrackTagsPage> {
  Set<TrackTag> _tags = {};
  late final Set<String> _selectedTags;

  bool _isLoading = true;
  bool _isSaving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();

    _selectedTags = widget.track.tags.map((tag) => tag.name).toSet();
    _loadTags();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit track tags'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.track.metadata.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            Expanded(
              child: _isLoading ? const Center(child: CircularProgressIndicator()) :
                _error != null ? Center(child: Text('Error : $_error')) :
                  TagSelectionView(
                    tags: _tags,
                    selectedTags: _selectedTags,
                    onToggle: _toggleTag,
                  ),
            ),
            if (_error != null && !_isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingMedium),
                child: Text(
                  'Could not save changes : $_error',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: ApplicationDimensions.spacingMedium),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isLoading || _isSaving || _error != null ? null : _confirm,
                      child: _isSaving ? const SizedBox(
                        width: 20.0,
                        height: 20.0,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0,
                        ),
                      ) : const Text('Confirm'),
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

  Future<void> _loadTags() async {
    try {
      final tags = await context.read<TrackTagsService>().getTags();

      if (!mounted) return;

      setState(() {
        _tags = tags;
        _isLoading = false;
      });
    } catch(error) {
      if (!mounted) return;

      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  void _toggleTag(String name) {
    setState(() {
      if (!_selectedTags.remove(name)) {
        _selectedTags.add(name);
      }
    });
  }

  Future<void> _confirm() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final service = context.read<TrackTagsService>();
      final originalNames = widget.track.tags.map((tag) => tag.name).toSet();

      await service.addTrackTags(widget.track.path, _selectedTags.difference(originalNames));
      await service.removeTrackTags(widget.track.path, originalNames.difference(_selectedTags));

      widget.track.tags = _tags.where((tag) => _selectedTags.contains(tag.name)).toSet();

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      
      setState(() {
        _isSaving = false;
        _error = error;
      });
    }
  }
}