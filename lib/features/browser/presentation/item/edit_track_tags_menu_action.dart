import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/item/track_menu_action.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/tags/presentation/edit_track_tags_page.dart';
import 'package:music_player/localization/localization.g.dart';

class EditTrackTagsMenuAction {
  static TrackMenuAction build({
    required BuildContext context,
    required Track track,
  }) {
    final t = Translations.of(context);
    
    return TrackMenuAction(
      label: t.editTags,
      icon: Icons.edit,
      onSelected: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EditTrackTagsPage(track: track),
          ),
        );
      },
    );
  }
}