import 'package:flutter/material.dart';
import '../models/category.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

class CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback? onTap;
  final bool isSelected;

  const CategoryCard({
    super.key,
    required this.category,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? category.color.withOpacity(0.12) : category.bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? category.color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: isSelected ? category.color : category.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _iconForName(category.iconName),
                color: isSelected ? Colors.white : category.color,
                size: 22,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? category.color : AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForName(String name) {
    switch (name) {
      case 'car': return Icons.directions_car;
      case 'layers': return Icons.layers;
      case 'zap': return Icons.bolt;
      case 'heart': return Icons.favorite;
      case 'scissors': return Icons.content_cut;
      case 'wind': return Icons.air;
      case 'paintbrush': return Icons.brush;
      case 'dumbbell': return Icons.fitness_center;
      default: return Icons.work;
    }
  }
}
