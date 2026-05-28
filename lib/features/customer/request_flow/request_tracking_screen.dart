import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../models/service_request.dart';
import '../../../providers/location_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/request_provider.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';
import '../../../widgets/rating_stars.dart';

class RequestTrackingScreen extends ConsumerStatefulWidget {
  const RequestTrackingScreen({super.key});

  @override
  ConsumerState<RequestTrackingScreen> createState() =>
      _RequestTrackingScreenState();
}

class _RequestTrackingScreenState
    extends ConsumerState<RequestTrackingScreen> {
  StreamSubscription<LatLng>? _movementSub;
  LatLng? _proPosition;
  int _etaMinutes = 15;
  Timer? _etaTimer;
  bool _mapReady = false;

  // Professional starts ~1.5 km away
  static const _proStart = LatLng(47.5050, 19.0550);

  @override
  void initState() {
    super.initState();
    _proPosition = _proStart;

    // Update status to onTheWay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(requestProvider.notifier).updateStatus(RequestStatus.onTheWay);
      _startMovement();
    });
  }

  void _startMovement() {
    final userLoc = ref.read(locationProvider).currentLocation;

    final stream = simulateMovement(
      start: _proStart,
      end: userLoc,
      duration: const Duration(seconds: 60),
      steps: 60,
    );

    _movementSub = stream.listen(
      (pos) {
        if (mounted) setState(() => _proPosition = pos);
      },
      onDone: () {
        if (!mounted) return;
        HapticFeedback.heavyImpact();
        ref.read(requestProvider.notifier).updateStatus(RequestStatus.arrived);
        ref.read(notificationProvider.notifier).show(
              'A szakember megérkezett! 🏠',
              'Kovács Béla az ajtód előtt van.',
            );
        setState(() => _etaMinutes = 0);
      },
    );

    // Count down ETA
    _etaTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _etaMinutes > 0) {
        setState(() => _etaMinutes--);
      }
    });
  }

  @override
  void dispose() {
    _movementSub?.cancel();
    _etaTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requestState = ref.watch(requestProvider);
    final pro = requestState.assignedProfessional;
    final request = requestState.activeRequest;
    final userLoc = ref.watch(locationProvider).currentLocation;

    if (pro == null || request == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Követés')),
        body: const Center(child: Text('Nincs aktív kérés')),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // ── Map ──────────────────────────────────────────────────────
          Positioned.fill(
            child: _proPosition != null
                ? _MapView(
                    userLoc: userLoc,
                    proLoc: _proPosition!,
                    onReady: () => setState(() => _mapReady = true),
                  )
                : Container(color: const Color(0xFFE8EDF3)),
          ),

          // ── Back button ──────────────────────────────────────────────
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

          // ── Bottom info panel ────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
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
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Pro info row
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundImage: NetworkImage(pro.avatarUrl),
                            radius: 28,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(pro.name,
                                    style: AppTextStyles.bodySemiBold),
                                RatingStars(
                                    rating: pro.rating,
                                    reviewCount: pro.reviewCount,
                                    size: 13),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              _ActionButton(
                                icon: Icons.phone_outlined,
                                onTap: () {},
                              ),
                              const SizedBox(width: 10),
                              _ActionButton(
                                icon: Icons.chat_outlined,
                                onTap: () => context.push('/chat/pro-001'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ETA banner
                      if (_etaMinutes > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.directions_car,
                                  color: Colors.white, size: 22),
                              const SizedBox(width: 10),
                              Text(
                                'Becsült érkezés: $_etaMinutes perc',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.white, size: 22),
                              SizedBox(width: 10),
                              Text(
                                'A szakember megérkezett!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Status stepper
                      _StatusStepper(status: request.status),
                    ],
                  ),
                ),
              ),
            ).animate().slideY(begin: 0.3, end: 0, duration: 400.ms),
          ),
        ],
      ),
    );
  }
}

class _MapView extends StatefulWidget {
  final LatLng userLoc;
  final LatLng proLoc;
  final VoidCallback onReady;

  const _MapView({
    required this.userLoc,
    required this.proLoc,
    required this.onReady,
  });

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  GoogleMapController? _ctrl;

  @override
  void didUpdateWidget(_MapView old) {
    super.didUpdateWidget(old);
    if (old.proLoc != widget.proLoc) {
      _ctrl?.animateCamera(CameraUpdate.newLatLng(widget.proLoc));
    }
  }

  @override
  Widget build(BuildContext context) {
    final midLat =
        (widget.userLoc.latitude + widget.proLoc.latitude) / 2;
    final midLng =
        (widget.userLoc.longitude + widget.proLoc.longitude) / 2;

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(midLat, midLng),
        zoom: 14.5,
      ),
      markers: {
        Marker(
          markerId: const MarkerId('user'),
          position: widget.userLoc,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure),
          infoWindow: const InfoWindow(title: 'Te'),
        ),
        Marker(
          markerId: const MarkerId('pro'),
          position: widget.proLoc,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueOrange),
          infoWindow: const InfoWindow(title: 'Kovács Béla'),
        ),
      },
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      onMapCreated: (c) {
        _ctrl = c;
        widget.onReady();
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 20, color: AppColors.primary),
      ),
    );
  }
}

class _StatusStepper extends StatelessWidget {
  final RequestStatus status;

  const _StatusStepper({required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (RequestStatus.accepted, 'Elfogadva'),
      (RequestStatus.onTheWay, 'Úton'),
      (RequestStatus.arrived, 'Megérkezett'),
      (RequestStatus.inProgress, 'Folyamatban'),
      (RequestStatus.completed, 'Kész'),
    ];

    final currentIdx =
        steps.indexWhere((s) => s.$1 == status).clamp(0, steps.length - 1);

    return Row(
      children: steps.asMap().entries.map((e) {
        final idx = e.key;
        final (_, label) = e.value;
        final isDone = idx <= currentIdx;
        final isActive = idx == currentIdx;
        final dotSize = isDone ? 22.0 : 16.0;

        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Left connector (skip for first item)
                  Expanded(
                    child: Container(
                      height: 1.5,
                      color: idx > 0 && idx <= currentIdx
                          ? AppColors.primary
                          : (idx > 0 ? AppColors.border : Colors.transparent),
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone ? AppColors.primary : AppColors.border,
                    ),
                    child: isDone
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                  // Right connector (skip for last item)
                  Expanded(
                    child: Container(
                      height: 1.5,
                      color: idx < currentIdx
                          ? AppColors.primary
                          : (idx < steps.length - 1 ? AppColors.border : Colors.transparent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                  color: isDone ? AppColors.primary : AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
