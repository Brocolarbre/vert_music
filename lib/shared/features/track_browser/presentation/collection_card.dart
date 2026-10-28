import 'package:flutter/material.dart';

class CollectionCard extends StatelessWidget {
  final IconData icon;

  const CollectionCard({
    super.key,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 100.0,
      child: Card(
        color: Color.from(alpha: 1.0, red: 0.89, green: 0.89, blue: 0.898),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Icon(
              icon,
              size: 32.0,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}