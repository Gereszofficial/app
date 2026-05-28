import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_professionals.dart';
import '../../models/professional.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/animated_pulse.dart';
import '../../widgets/primary_button.dart';
import 'request_flow/request_type_sheet.dart';

class ProfessionalDetailScreen extends ConsumerStatefulWidget {
  final String professionalId;
  const ProfessionalDetailScreen({super.key, required this.professionalId});

  @override
  ConsumerState<ProfessionalDetailScreen> createState() =>
      _ProfessionalDetailScreenState();
}

class _ProfessionalDetailScreenState
    extends ConsumerState<ProfessionalDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pro = mockProfessionals.firstWhere(
      (p) => p.id == widget.professionalId,
      orElse: () => mockProfessionals.first,
    );
    final reviews = mockReviewsMap[pro.id] ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Cover image + profile overlap ────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => context.push('/chat/${pro.id}'),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.chat_outlined,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (pro.coverUrl != null)
                    CachedNetworkImage(
                      imageUrl: pro.coverUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          Container(color: AppColors.primary),
                    )
                  else
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.5),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              children: [
                // Profile card overlap
                Transform.translate(
                  offset: const Offset(0, -30),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 20,
                            offset: Offset(0, -4),
                            color: AppColors.cardShadow,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: CachedNetworkImage(
                                      imageUrl: pro.avatarUrl,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      errorWidget: (_, __, ___) => Container(
                                        width: 80,
                                        height: 80,
                                        color: AppColors.surface,
                                        child: const Icon(Icons.person, size: 40),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 4,
                                    right: 4,
                                    child: OnlineDot(
                                      isOnline: pro.isOnline,
                                      size: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(pro.name,
                                            style: AppTextStyles.h5),
                                        const SizedBox(width: 6),
                                        if (pro.isVerified)
                                          const Icon(Icons.verified,
                                              size: 18,
                                              color: AppColors.primaryLight),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(pro.categoryName,
                                        style: AppTextStyles.label),
                                    const SizedBox(height: 6),
                                    RatingStars(
                                      rating: pro.rating,
                                      reviewCount: pro.reviewCount,
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Stats row
                          Row(
                            children: [
                              _StatChip(
                                  label: '${pro.yearsOfExperience} év',
                                  subtitle: 'tapasztalat'),
                              const SizedBox(width: 12),
                              _StatChip(
                                  label: '${pro.completedJobs.toInt()}',
                                  subtitle: 'elvégzett munka'),
                              const SizedBox(width: 12),
                              _StatChip(
                                  label: pro.isOnline
                                      ? 'Elérhető'
                                      : 'Offline',
                                  subtitle: 'jelenleg',
                                  isOnline: pro.isOnline),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Tabs
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelStyle: AppTextStyles.bodySemiBold
                        .copyWith(fontSize: 13),
                    unselectedLabelStyle: AppTextStyles.body
                        .copyWith(fontSize: 13),
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 2.5,
                    tabs: const [
                      Tab(text: 'Bemutatkozás'),
                      Tab(text: 'Szolgáltatások'),
                      Tab(text: 'Galéria'),
                      Tab(text: 'Vélemények'),
                    ],
                  ),
                ),

                SizedBox(
                  height: 400,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _BioTab(bio: pro.bio),
                      _ServicesTab(services: pro.services),
                      _GalleryTab(urls: pro.galleryUrls),
                      _ReviewsTab(reviews: reviews),
                    ],
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),

      // ── Sticky CTA bottom bar ─────────────────────────────────────────
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => RequestTypeSheet(
                        categoryId: pro.categoryId,
                        categoryName: pro.categoryName,
                        professionalId: pro.id,
                      ),
                    );
                  },
                  icon: const Icon(Icons.flash_on, size: 18),
                  label: const Text('Most kell'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.push(
                      '/customer/request/scheduled?cat=${pro.categoryId}&catName=${Uri.encodeComponent(pro.categoryName)}',
                    );
                  },
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: const Text('Időpontfoglalás'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: IconButton(
                  icon: const Icon(Icons.chat_outlined,
                      color: AppColors.primary),
                  onPressed: () => context.push('/chat/${pro.id}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool? isOnline;

  const _StatChip({
    required this.label,
    required this.subtitle,
    this.isOnline,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOnline == null
        ? AppColors.primary
        : (isOnline! ? AppColors.online : AppColors.textMuted);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _BioTab extends StatelessWidget {
  final String bio;
  const _BioTab({required this.bio});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Text(bio, style: AppTextStyles.bodyLarge),
    );
  }
}

class _ServicesTab extends StatelessWidget {
  final List<ProfessionalService> services;
  const _ServicesTab({required this.services});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: services.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final s = services[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name, style: AppTextStyles.bodySemiBold),
                    if (s.description != null) ...[
                      const SizedBox(height: 4),
                      Text(s.description!,
                          style: AppTextStyles.caption),
                    ],
                  ],
                ),
              ),
              Text(
                '${s.priceFrom.toStringAsFixed(0)} Ft\n/${s.unit}',
                textAlign: TextAlign.right,
                style: AppTextStyles.bodySemiBold
                    .copyWith(color: AppColors.primary),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GalleryTab extends StatelessWidget {
  final List<String> urls;
  const _GalleryTab({required this.urls});

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) {
      return const Center(
        child: Text('Nincs galéria kép',
            style: TextStyle(color: AppColors.textMuted)),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: urls.length,
      itemBuilder: (_, i) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CachedNetworkImage(
          imageUrl: urls[i],
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) =>
              Container(color: AppColors.surface),
        ),
      ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final List reviews;
  const _ReviewsTab({required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const Center(
        child: Text('Még nincs vélemény',
            style: TextStyle(color: AppColors.textMuted)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      itemBuilder: (_, i) {
        final r = reviews[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: NetworkImage(r.authorAvatar),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(r.authorName,
                        style: AppTextStyles.bodySemiBold),
                  ),
                  RatingStars(
                      rating: r.rating,
                      showCount: false,
                      size: 13),
                ],
              ),
              const SizedBox(height: 10),
              Text(r.text, style: AppTextStyles.body),
            ],
          ),
        );
      },
    );
  }
}
