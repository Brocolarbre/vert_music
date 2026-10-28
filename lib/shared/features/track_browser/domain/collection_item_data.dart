import 'package:flutter/material.dart';

class CollectionItemData {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const CollectionItemData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}