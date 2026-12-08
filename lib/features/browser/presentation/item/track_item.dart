import 'package:flutter/material.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/browser/presentation/item/track_menu_action.dart';
import 'package:vert_music/core/theme/colors.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/core/utils/time_converter.dart';

class TrackItem extends StatelessWidget {
  final Track track;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback? onSelectionToggle;
  final int? reorderIndex;
  final List<TrackMenuAction> menuActions;

  const TrackItem({
    super.key,
    required this.track,
    required this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.isPlaying = false,
    this.onSelectionToggle,
    this.reorderIndex,
    this.menuActions = const [],
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelectionMode = onSelectionToggle != null;

    final dragIndex = reorderIndex;

    final Widget item = InkWell(
      onTap: isSelectionMode ? onSelectionToggle : onTap,
      onLongPress: isSelectionMode ? null : onLongPress,
      borderRadius: BorderRadius.circular(ApplicationDimensions.radiusSmall),
      child: Row(
        children: [
          SizedBox(
            width: ApplicationDimensions.spacingExtraLarge,
            child: Center(
              child: isSelectionMode
                ? Checkbox(value: isSelected, onChanged: (_) => onSelectionToggle!())
                : dragIndex != null
                  ? Icon(
                        Icons.drag_handle,
                        size: ApplicationDimensions.iconSmall,
                        color: theme.colorScheme.onSurfaceVariant,
                    )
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
                    Expanded(
                      child: Text(
                        track.metadata.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(color: isPlaying ? ApplicationColors.primary : null),
                      ),
                    ),
                    SizedBox(width: ApplicationDimensions.spacingMedium),
                    if (isPlaying)
                      Icon(
                        Icons.play_arrow_rounded,
                        color: ApplicationColors.primary,
                        size: ApplicationDimensions.iconSmall,
                      ),
                    SizedBox(width: ApplicationDimensions.spacingSmall),
                    Text(
                      TimeConverter.timeToString(track.metadata.duration),
                      style: TextStyle(
                        color: isPlaying ? ApplicationColors.primary : theme.colorScheme.onSurfaceVariant,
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

    return dragIndex != null
      ? ReorderableDragStartListener(
          index: dragIndex,
          child: item,
        )
      : item;
  }
}