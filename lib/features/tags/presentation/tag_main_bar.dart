import 'package:flutter/material.dart';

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
          padding: const EdgeInsets.all(8.0),
          icon: const Icon(Icons.add),
          iconSize: 36.0,
          onPressed: () {
            onCreate();
          }),
      ],
    );
  }
}