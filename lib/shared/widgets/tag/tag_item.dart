import 'package:flutter/material.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/utils/color_utils.dart';

class TagItem extends StatelessWidget {
  final TrackTag tag;
  final bool isSelected;
  final VoidCallback onTap;

  const TagItem({
    super.key,
    required this.tag,
    required this.isSelected,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final Color color = ColorUtils.hexadecimalToColor(tag.color);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
        decoration: BoxDecoration(
          border: Border.all(
            width: 1.5,
            color: isSelected ? Colors.white : color
          ),
          borderRadius: BorderRadius.circular(24.0),
          color: isSelected ? color : Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.0,
              height: 12.0,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : color,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 8.0),
            Text(
              tag.name,
              style: TextStyle(
                color: isSelected ? Colors.white : color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}