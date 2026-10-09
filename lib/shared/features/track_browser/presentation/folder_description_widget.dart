import 'package:flutter/material.dart';

class FolderDescriptionWidget extends StatelessWidget {
  final String title;
  final int trackCount;

  const FolderDescriptionWidget({
    super.key,
    required this.title,
    required this.trackCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.left,
        ),
        Text(
          '$trackCount tracks',
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.left,
        ),
      ],
    );
  }
}
