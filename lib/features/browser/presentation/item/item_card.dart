import 'package:flutter/material.dart';
import 'package:vert_music/core/theme/colors.dart';
import 'package:vert_music/core/theme/dimensions.dart';

class ItemCard extends StatelessWidget {
  final IconData icon;
  final double borderRadius;

  const ItemCard({
    super.key,
    required this.icon,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.secondaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          icon,
          size: ApplicationDimensions.iconMedium,
          color: ApplicationColors.white, // colorScheme.surface
        ),
      ),
    );
  }
}