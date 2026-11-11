import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class TagMainBar extends StatelessWidget {
  final VoidCallback onCreate;

  const TagMainBar({
    super.key,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          padding: const EdgeInsets.all(ApplicationDimensions.spacingSmall),
          icon: const Icon(Icons.add),
          iconSize: ApplicationDimensions.iconMedium,
          onPressed: () {
            onCreate();
          }),
      ],
    );
  }
}