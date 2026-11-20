import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/track_menu_action.dart';
import 'package:music_player/theme/tokens/application_colors.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:music_player/utils/time_utils.dart';

class TrackItem extends StatelessWidget {
  final Track track;
  final VoidCallback onTap;
  final bool isSelected;
  final VoidCallback? onSelectionToggle;
  final List<TrackMenuAction> menuActions;

  const TrackItem({
    super.key,
    required this.track,
    required this.onTap,
    this.isSelected = false,
    this.onSelectionToggle,
    this.menuActions = const [],
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelectionMode = onSelectionToggle != null;

    return InkWell(
      onTap: isSelectionMode ? onSelectionToggle : onTap,
      borderRadius: BorderRadius.circular(ApplicationDimensions.radiusSmall),
      child: Row(
        children: [
          SizedBox(
            width: ApplicationDimensions.spacingExtraLarge,
            child: Center(
              child: isSelectionMode
                ? Checkbox(value: isSelected, onChanged: (_) => onSelectionToggle!())
                : Text('-'),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: ApplicationDimensions.spacingMedium),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: ApplicationDimensions.spacingMedium),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: theme.dividerColor.withValues(alpha: ApplicationColors.opacitySubtle),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child:
                      Text(
                        track.metadata.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    SizedBox(width: ApplicationDimensions.spacingMedium),
                    Text(
                      TimeUtils.timeToString(track.metadata.duration),
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (!isSelectionMode && menuActions.isNotEmpty) ...[
                      SizedBox(width: ApplicationDimensions.spacingSmall),
                      PopupMenuButton<TrackMenuAction>(
                        icon: Icon(
                          Icons.more_vert,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        padding: EdgeInsets.zero,
                        onSelected: (action) => action.onSelected(),
                        itemBuilder: (_) => menuActions.map((action) {
                          return PopupMenuItem<TrackMenuAction>(
                            value: action,
                            child: Row(
                              children: [
                                if (action.icon != null) ...[
                                  Icon(action.icon, size: 20.0),
                                  const SizedBox(width: ApplicationDimensions.spacingSmall),
                                ],
                                Text(action.label),
                              ],
                            ),
                          );
                        }).toList(),
                        style: IconButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: Size.zero,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}