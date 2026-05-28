import 'package:flutter/material.dart';
import '../models/category.dart';

final mockCategories = <Category>[
  const Category(
    id: 'auto',
    name: 'Autószerelő',
    iconName: 'car',
    color: Color(0xFF3B82F6),
    bgColor: Color(0xFFEFF6FF),
  ),
  const Category(
    id: 'burkolo',
    name: 'Burkoló',
    iconName: 'layers',
    color: Color(0xFFF59E0B),
    bgColor: Color(0xFFFFFBEB),
  ),
  const Category(
    id: 'villany',
    name: 'Villanyszerelő',
    iconName: 'zap',
    color: Color(0xFFEAB308),
    bgColor: Color(0xFFFEFCE8),
  ),
  const Category(
    id: 'masszor',
    name: 'Masszőr',
    iconName: 'heart',
    color: Color(0xFFEC4899),
    bgColor: Color(0xFFFDF2F8),
  ),
  const Category(
    id: 'fodrasz',
    name: 'Fodrász',
    iconName: 'scissors',
    color: Color(0xFF8B5CF6),
    bgColor: Color(0xFFF5F3FF),
  ),
  const Category(
    id: 'klimas',
    name: 'Klímás',
    iconName: 'wind',
    color: Color(0xFF14B8A6),
    bgColor: Color(0xFFF0FDFA),
  ),
  const Category(
    id: 'festo',
    name: 'Festő',
    iconName: 'paintbrush',
    color: Color(0xFFEF4444),
    bgColor: Color(0xFFFEF2F2),
  ),
  const Category(
    id: 'edzo',
    name: 'Edző',
    iconName: 'dumbbell',
    color: Color(0xFF10B981),
    bgColor: Color(0xFFF0FDF4),
  ),
];
