import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_categories.dart';
import '../../data/mock_professionals.dart';
import '../../providers/location_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/professional_card.dart';
import 'request_flow/request_type_sheet.dart';

class CategoryScreen extends ConsumerWidget {
  final String categoryId;
  const CategoryScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(locationProvider);
    final category = mockCategories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => mockCategories.first,
    );
    final professionals = mockProfessionals
        .where((p) => p.categoryId == categoryId)
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: category.color,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                category.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [category.color, category.color.withOpacity(0.7)],
                  ),
                ),
                child: Center(
                  child: Icon(Icons.home_repair_service,
                      color: Colors.white.withOpacity(0.2), size: 120),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick action row
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.flash_on,
                        label: 'Most kell',
                        color: AppColors.accent,
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => RequestTypeSheet(
                            categoryId: categoryId,
                            categoryName: category.name,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.calendar_today,
                        label: 'Időpontfoglalás',
                        color: AppColors.primary,
                        onTap: () => context.push(
                          '/customer/request/scheduled?cat=$categoryId&catName=${Uri.encodeComponent(category.name)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  '${professionals.length} szakember',
                  style: AppTextStyles.h5,
                ),
                Text(
                  'Budapest közelében',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 16),

                if (professionals.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text(
                        'Még nincs elérhető szakember\nebben a kategóriában.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  )
                else
                  ...professionals.map(
                    (p) => ProfessionalListTile(
                      professional: p,
                      userLat: location.currentLocation.latitude,
                      userLng: location.currentLocation.longitude,
                      onTap: () =>
                          context.push('/customer/professional/${p.id}'),
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
