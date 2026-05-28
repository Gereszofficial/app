import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final String iconName;
  final Color color;
  final Color bgColor;

  const Category({
    required this.id,
    required this.name,
    required this.iconName,
    required this.color,
    required this.bgColor,
  });
}
