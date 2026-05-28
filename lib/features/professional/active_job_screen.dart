import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../data/mock_requests.dart';
import '../../providers/notification_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';

enum _JobStep { onTheWay, arrived, inProgress, done }

class ActiveJobScreen extends ConsumerStatefulWidget {
  const ActiveJobScreen({super.key});

  @override
  ConsumerState<ActiveJobScreen> createState() => _ActiveJobScreenState();
}

class _ActiveJobScreenState extends ConsumerState<ActiveJobScreen> {
  _JobStep _step = _JobStep.onTheWay;

  static const _customerLoc = LatLng(47.4979, 19.0402);
  static const _proStart = LatLng(47.5050, 19.0550);

  void _advance() {
    HapticFeedback.mediumImpact();
    final next = switch (_step) {
      _JobStep.onTheWay => _JobStep.arrived,
      _JobStep.arrived => _JobStep.inProgress,
      _JobStep.inProgress => _JobStep.done,
      _JobStep.done => _JobStep.done,
    };

    final notif = switch (next) {
      _JobStep.arrived => ('Megérkeztél! 🏠', 'Az ügyfél értesítést kapott.'),
      _JobStep.inProgress => ('Munka megkezdve 🔨', 'Jó munkát!'),
      _JobStep.done => ('Munka kész! ✅', 'Kiválóan dolgoztál ma.'),
      _ => null,
    };

    if (notif != null) {
      ref.read(notificationProvider.notifier).show(notif.$1, notif.$2);
    }

    setState(() => _step = next);

    if (next == _JobStep.done) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) context.go('/professional');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final req = demoIncomingRequest;

    return Scaffold(
      body: Stack(
        children: [
          // Map
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(47.5015, 19.0476),
                zoom: 14.5,
              ),
              markers: {
                const Marker(
                  markerId: MarkerId('customer'),
                  position: _customerLoc,
                  infoWindow: InfoWindow(title: 'Ügyfél'),
                ),
                Marker(
                  markerId: const MarkerId('me'),
                  position: _proStart,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueAzure),
                  infoWindow: const InfoWindow(title: 'Te'),
                ),
              },
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
            ),
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(blurRadius: 8, color: AppColors.cardShadow)
                  ],
                ),
                child: const Icon(Icons.arrow_back, size: 20),
              ),
            ),
          ),

          // Bottom panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 20,
                    offset: Offset(0, -4),
                    color: AppColors.cardShadow,
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Customer info
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: NetworkImage(
                              req.customerAvatarUrl ?? 'https://picsum.photos/seed/29/300/300'),
                          radius: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(req.customerName ?? 'Ügyfél',
                                  style: AppTextStyles.bodySemiBold),
                              Text(req.categoryName,
                                  style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            _ActionBtn(
                              icon: Icons.phone_outlined,
                              onTap: () {},
                            ),
                            const SizedBox(width: 8),
                            _ActionBtn(
                              icon: Icons.chat_outlined,
                              onTap: () => context.push('/chat/pro-001'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Step progress indicator
                    _StepProgressBar(step: _step),
                    const SizedBox(height: 16),

                    // CTA button
                    if (_step != _JobStep.done)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _advance,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _stepColor(_step),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            _stepLabel(_step),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle,
                                color: AppColors.success, size: 24),
                            SizedBox(width: 10),
                            Text(
                              'Munka befejezve! Visszatérés...',
                              style: TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ).animate().slideY(begin: 0.3, end: 0, duration: 400.ms),
          ),
        ],
      ),
    );
  }

  String _stepLabel(_JobStep step) => switch (step) {
        _JobStep.onTheWay => '✓ Megérkeztem',
        _JobStep.arrived => '🔨 Munkát megkezdtem',
        _JobStep.inProgress => '✅ Munka kész',
        _JobStep.done => 'Kész',
      };

  Color _stepColor(_JobStep step) => switch (step) {
        _JobStep.onTheWay => AppColors.primary,
        _JobStep.arrived => AppColors.warning,
        _JobStep.inProgress => AppColors.success,
        _JobStep.done => AppColors.success,
      };
}

class _StepProgressBar extends StatelessWidget {
  final _JobStep step;
  const _StepProgressBar({required this.step});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (_JobStep.onTheWay, '🚗', 'Úton'),
      (_JobStep.arrived, '🏠', 'Megérkezett'),
      (_JobStep.inProgress, '🔨', 'Folyamatban'),
      (_JobStep.done, '✅', 'Kész'),
    ];
    final idx = steps.indexWhere((s) => s.$1 == step);

    return Row(
      children: steps.asMap().entries.map((e) {
        final i = e.key;
        final (_, emoji, label) = e.value;
        final isDone = i <= idx;

        return Expanded(
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isDone ? FontWeight.w700 : FontWeight.w400,
                  color: isDone ? AppColors.primary : AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: isDone ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ActionBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.primary),
      ),
    );
  }
}
