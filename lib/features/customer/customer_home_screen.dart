import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_categories.dart';
import '../../data/mock_professionals.dart';
import '../../models/service_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/request_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/animated_pulse.dart';
import '../../widgets/category_card.dart';
import '../../widgets/professional_card.dart';
import 'request_flow/request_type_sheet.dart';

const _searchHints = [
  'Pl. burkoló...',
  'Pl. autószerelő...',
  'Pl. fodrász...',
  'Pl. villanyszerelő...',
  'Pl. masszőr...',
];

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  int _hintIndex = 0;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    _hintTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      setState(() => _hintIndex = (_hintIndex + 1) % _searchHints.length);
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final location = ref.watch(locationProvider);
    final requestState = ref.watch(requestProvider);
    final notifState = ref.watch(notificationProvider);
    final user = auth.currentUser;

    final onlinePros = mockProfessionals
        .where((p) => p.isOnline)
        .take(8)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App bar ──────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            scrolledUnderElevation: 1,
            titleSpacing: 16,
            title: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: user != null
                      ? NetworkImage(user.avatarUrl)
                      : null,
                  backgroundColor: AppColors.surface,
                  child: user == null
                      ? const Icon(Icons.person, size: 18)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {},
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          location.locationName,
                          style: AppTextStyles.bodySemiBold
                              .copyWith(color: AppColors.primary),
                        ),
                        const Icon(Icons.keyboard_arrow_down,
                            size: 16, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => context.push('/notifications'),
                  ),
                  if (notifState.unreadCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${notifState.unreadCount}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Active request sticky card ─────────────────────
                if (requestState.activeRequest != null &&
                    requestState.activeRequest!.status != RequestStatus.completed)
                  _ActiveRequestBanner(
                    request: requestState.activeRequest!,
                    proName: requestState.assignedProfessional?.name,
                  ).animate().fadeIn().slideY(begin: -0.3, end: 0),

                const SizedBox(height: 20),

                // ── Hero search block ──────────────────────────────
                _HeroSearchBlock(
                  hintText: _searchHints[_hintIndex],
                  onInstant: () => _openRequestSheet(context, null, null),
                  onScheduled: () => _openRequestSheet(context, null, null, scheduled: true),
                  onSearchTap: () => context.push('/customer/search?q='),
                ).animate().fadeIn(duration: 400.ms),

                const SizedBox(height: 28),

                // ── Categories ────────────────────────────────────
                Text('Kategóriák', style: AppTextStyles.h5),
                const SizedBox(height: 14),
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: mockCategories.length,
                  itemBuilder: (context, i) => CategoryCard(
                    category: mockCategories[i],
                    onTap: () => context.push(
                        '/customer/category/${mockCategories[i].id}'),
                  ),
                ),

                const SizedBox(height: 28),

                // ── Nearby professionals ───────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Közeledben elérhető', style: AppTextStyles.h5),
                    TextButton(
                      onPressed: () =>
                          context.push('/customer/search?q=&cat=all'),
                      child: const Text('Mind'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 240,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: onlinePros.length,
                    itemBuilder: (_, i) => ProfessionalCard(
                      professional: onlinePros[i],
                      userLat: location.currentLocation.latitude,
                      userLng: location.currentLocation.longitude,
                      onTap: () => context
                          .push('/customer/professional/${onlinePros[i].id}'),
                    ).animate().fadeIn(delay: (i * 60).ms),
                  ),
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _openRequestSheet(
    BuildContext context,
    String? categoryId,
    String? categoryName, {
    bool scheduled = false,
  }) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RequestTypeSheet(
        categoryId: categoryId,
        categoryName: categoryName,
      ),
    );
  }
}

// ─── Active request sticky banner ─────────────────────────────────────────

class _ActiveRequestBanner extends ConsumerWidget {
  final ServiceRequest request;
  final String? proName;

  const _ActiveRequestBanner({required this.request, this.proName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTracking = request.status == RequestStatus.onTheWay ||
        request.status == RequestStatus.arrived ||
        request.status == RequestStatus.inProgress;
    final statusText = _statusLabel(request.status);

    return GestureDetector(
      onTap: isTracking
          ? () => context.push('/customer/request/tracking')
          : null,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryLight],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.directions_car,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    proName != null
                        ? '$proName $statusText'
                        : statusText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    request.categoryName,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isTracking)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Követés',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(RequestStatus status) {
    switch (status) {
      case RequestStatus.searching: return 'keresés folyamatban...';
      case RequestStatus.accepted: return 'elfogadta a kérésed';
      case RequestStatus.onTheWay: return '⏱ úton van hozzád';
      case RequestStatus.arrived: return '✓ megérkezett';
      case RequestStatus.inProgress: return '🔨 munka folyamatban';
      default: return '';
    }
  }
}

// ─── Hero search block ──────────────────────────────────────────────────────

class _HeroSearchBlock extends StatelessWidget {
  final String hintText;
  final VoidCallback onInstant;
  final VoidCallback onScheduled;
  final VoidCallback onSearchTap;

  const _HeroSearchBlock({
    required this.hintText,
    required this.onInstant,
    required this.onScheduled,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Milyen segítségre van szükséged?', style: AppTextStyles.h5),
          const SizedBox(height: 14),
          // Search field
          GestureDetector(
            onTap: onSearchTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppColors.textMuted, size: 20),
                  const SizedBox(width: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Text(
                      hintText,
                      key: ValueKey(hintText),
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Instant button — pulsing
              Expanded(
                child: _PulsingButton(
                  label: 'Most kell segítség',
                  icon: Icons.flash_on,
                  color: AppColors.accent,
                  onTap: onInstant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onScheduled,
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: const Text('Időpontot foglalnék'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PulsingButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _PulsingButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(begin: 1.0, end: 1.03, duration: 1200.ms, curve: Curves.easeInOut),
    );
  }
}
