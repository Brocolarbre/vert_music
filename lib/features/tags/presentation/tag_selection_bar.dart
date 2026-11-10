import 'package:flutter/material.dart';

class TagSelection extends StatelessWidget {
  final int selectedTagsCount;
  final VoidCallback onAssign;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TagSelection({
    super.key,
    required this.selectedTagsCount,
    required this.onAssign,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.list),
          iconSize: 36.0,
          onPressed: () {
            onAssign();
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete),
          iconSize: 36.0,
          onPressed: () {
            onDelete();
          },
        ),
        if (selectedTagsCount == 1)
          IconButton(
            icon: const Icon(Icons.edit),
            iconSize: 36.0,
            onPressed: () {
              onEdit();
            },
          ),
      ],
    );
  }
}