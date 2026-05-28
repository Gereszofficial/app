import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../data/mock_requests.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/notification_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/animated_pulse.dart';
import 'incoming_request_sheet.dart';

final _isOnlineProvider = StateProvider<bool>((ref) => true);

class ProfessionalHomeScreen extends ConsumerWidget {
  const ProfessionalHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).currentUser;
    final isOnline = ref.watch(_isOnlineProvider);
    final location = ref.watch(locationProvider);
    final notifCount = ref.watch(
      notificationProvider.select((s) => s.unreadCount),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Map background ────────────────────────────────────────────
          Positioned.fill(
            child: Opacity(
              opacity: 0.35,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: location.currentLocation,
                  zoom: 14,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('me'),
                    position: location.currentLocation,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueAzure),
                  ),
                  // A few nearby ghost professionals
                  Marker(
                    markerId: const MarkerId('g1'),
                    position: const LatLng(47.5020, 19.0450),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueViolet),
                    alpha: 0.5,
                  ),
                  Marker(
                    markerId: const MarkerId('g2'),
                    position: const LatLng(47.4940, 19.0520),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueViolet),
                    alpha: 0.5,
                  ),
                },
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                liteModeEnabled: true,
                onMapCreated: (_) {},
              ),
            ),
          ),

          // ── Main content ──────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: user != null
                            ? NetworkImage(user.avatarUrl)
                            : null,
                        radius: 22,
                        backgroundColor: AppColors.surface,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Szia, ${user?.name.split(' ').first ?? 'Béla'}!',
                                style: AppTextStyles.h5),
                            Text(location.locationName,
                                style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_outlined),
                            onPressed: () =>
                                context.push('/notifications'),
                          ),
                          if (notifCount > 0)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: const BoxDecoration(
                                  color: AppColors.danger,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '$notifCount',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Online/offline toggle card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _OnlineToggleCard(isOnline: isOnline),
                ).animate().fadeIn().slideY(begin: 0.2, end: 0),

                const SizedBox(height: 16),

                // Stats row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _StatCard(
                          label: 'Mai bevétel',
                          value: '24 500 Ft',
                          icon: Icons.account_balance_wallet_outlined,
                          color: AppColors.success),
                      const SizedBox(width: 12),
                      _StatCard(
                          label: 'Elfogadott',
                          value: '3',
                          icon: Icons.check_circle_outline,
                          color: AppColors.primaryLight),
                      const SizedBox(width: 12),
                      _StatCard(
                          label: 'Elutasított',
                          value: '1',
                          icon: Icons.cancel_outlined,
                          color: AppColors.danger),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0, delay: 100.ms),

                const SizedBox(height: 16),

                // Live status
                if (isOnline)
                  _LiveStatusCard()
                      .animate()
                      .fadeIn(delay: 200.ms)
                      .slideY(begin: 0.2, end: 0, delay: 200.ms),

                const Spacer(),
              ],
            ),
          ),
        ],
      ),

      // ── FAB (DEBUG only) ──────────────────────────────────────────────
      floatingActionButton: kDebugMode
          ? FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.heavyImpact();
                ref.read(notificationProvider.notifier).show(
                      '🚨 Új kérés érkezett!',
                      'Horváth Pálné · Villanyszerelő · 1.4 km',
                    );
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  isDismissible: false,
                  backgroundColor: Colors.transparent,
                  builder: (_) => IncomingRequestSheet(
                    request: demoIncomingRequest,
                  ),
                );
              },
              icon: const Icon(Icons.theater_comedy),
              label: const Text('Demo kérés'),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }
}

class _OnlineToggleCard extends ConsumerWidget {
  final bool isOnline;
  const _OnlineToggleCard({required this.isOnline});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        ref.read(_isOnlineProvider.notifier).state = !isOnline;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isOnline
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                )
              : null,
          color: isOnline ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isOnline
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
          border: isOnline
              ? null
              : Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            if (isOnline)
              AnimatedPulse(
                size: 48,
                color: Colors.white.withOpacity(0.8),
                child: const Icon(Icons.wifi, color: AppColors.primary,
                    size: 20),
              )
            else
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.wifi_off,
                    color: AppColors.textMuted, size: 24),
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isOnline ? 'Aktív, kéréseket fogadsz' : 'Offline',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: isOnline ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOnline
                        ? 'Érintsd meg az offline állapothoz'
                        : 'Érintsd meg a bekapcsoláshoz',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOnline
                          ? Colors.white.withOpacity(0.8)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: isOnline,
              onChanged: (v) {
                HapticFeedback.mediumImpact();
                ref.read(_isOnlineProvider.notifier).state = v;
              },
              activeColor: Colors.white,
              activeTrackColor: Colors.white.withOpacity(0.4),
              inactiveThumbColor: AppColors.textMuted,
              inactiveTrackColor: AppColors.border,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
                blurRadius: 8, offset: Offset(0, 2), color: AppColors.cardShadow)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15, color: color)),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textMuted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _LiveStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.success.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                  color: AppColors.success, shape: BoxShape.circle),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(begin: 0.8, end: 1.2, duration: 800.ms),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Várok új kérést...',
                style: TextStyle(
                    color: AppColors.success, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
