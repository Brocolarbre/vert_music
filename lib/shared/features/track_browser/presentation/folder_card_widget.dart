import 'package:flutter/material.dart';

class FolderCardWidget extends StatelessWidget {
  const FolderCardWidget({ super.key });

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
              Icons.folder,
              size: 32.0,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}