import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';

class RequestTypeSheet extends StatelessWidget {
  final String? categoryId;
  final String? categoryName;
  final String? professionalId;

  const RequestTypeSheet({
    super.key,
    this.categoryId,
    this.categoryName,
    this.professionalId,
  });

  @override
  Widget build(BuildContext context) {
    final cat = categoryId ?? 'villany';
    final catName = categoryName ?? 'Villanyszerelő';

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('Hogyan segíthetünk?', style: AppTextStyles.h4),
            const SizedBox(height: 8),
            Text(
              catName,
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            _TypeCard(
              emoji: '🚨',
              title: 'Azonnali segítség',
              subtitle: 'Most kell, sürgős',
              description: 'A közeli elérhető szakembereket értesítjük',
              color: AppColors.accent,
              onTap: () {
                context.pop();
                context.push(
                  '/customer/request/instant'
                  '?cat=$cat&catName=${Uri.encodeComponent(catName)}',
                );
              },
            ),
            const SizedBox(height: 16),
            _TypeCard(
              emoji: '📅',
              title: 'Időpontot foglalnék',
              subtitle: 'Tervezhető munka, ráérek',
              description: 'Te választod a napot és időpontot',
              color: AppColors.primary,
              onTap: () {
                context.pop();
                context.push(
                  '/customer/request/scheduled'
                  '?cat=$cat&catName=${Uri.encodeComponent(catName)}',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _TypeCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 28)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.h5.copyWith(color: color)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.bodySemiBold
                          .copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(description,
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 14, color: color.withOpacity(0.6)),
          ],
        ),
      ),
    );
  }
}
