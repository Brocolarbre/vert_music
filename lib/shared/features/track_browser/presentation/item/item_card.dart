import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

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
    return Card(
      color: const Color.from(alpha: 1.0, red: 0.89, green: 0.89, blue: 0.898),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          icon,
          size: ApplicationDimensions.iconMedium,
          color: Colors.white,
        ),
      ),
    );
  }
}