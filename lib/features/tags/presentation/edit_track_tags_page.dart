import 'package:flutter/material.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/tags/domain/tag.dart';
import 'package:music_player/features/tags/domain/tag_repository.dart';
import 'package:music_player/shared/widgets/tag_selection_view.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';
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
  Set<Tag> _tags = {};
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
    final t = Translations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(t.editTrackTags),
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
                _error != null ? Center(child: Text(t.tagsLoadError(error: _error.toString()))) :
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
                  t.tagsSaveError(error: _error.toString()),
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
                      child: Text(t.cancel),
                    ),
                  ),
                  const SizedBox(width: ApplicationDimensions.spacingMedium),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isLoading || _isSaving || _error != null ? null : _confirm,
                      child: _isSaving
                        ? const CircularProgressIndicator(
                            strokeWidth: ApplicationDimensions.borderThick,
                        )
                        : Text(t.confirm),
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
      final tags = await context.read<TagRepository>().getTags();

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
      final tagRepository = context.read<TagRepository>();
      final originalNames = widget.track.tags.map((tag) => tag.name).toSet();

      await tagRepository.addTrackTags(widget.track.path, _selectedTags.difference(originalNames));
      await tagRepository.removeTrackTags(widget.track.path, originalNames.difference(_selectedTags));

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