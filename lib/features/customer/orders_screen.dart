import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_professionals.dart';
import '../../data/mock_requests.dart';
import '../../models/service_request.dart';
import '../../providers/request_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/request_card.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requestState = ref.watch(requestProvider);
    final activeRequest = requestState.activeRequest;
    final assignedPro = requestState.assignedProfessional;

    final activeList = activeRequest != null &&
            activeRequest.status != RequestStatus.completed &&
            activeRequest.status != RequestStatus.cancelled
        ? [activeRequest]
        : <ServiceRequest>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rendelések'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Aktív'),
            Tab(text: 'Múltbeli'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Active
          activeList.isEmpty
              ? _EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Nincs aktív rendelés',
                  subtitle: 'Keress szakembert a főoldalon',
                  actionLabel: 'Szakember keresése',
                  onAction: () => context.go('/customer'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: activeList.length,
                  itemBuilder: (_, i) => RequestCard(
                    request: activeList[i],
                    professionalName: assignedPro?.name,
                    onTap: activeList[i].status == RequestStatus.onTheWay ||
                            activeList[i].status == RequestStatus.arrived ||
                            activeList[i].status == RequestStatus.inProgress
                        ? () => context.push('/customer/request/tracking')
                        : null,
                  ),
                ),

          // Past
          mockPastRequests.isEmpty
              ? _EmptyState(
                  icon: Icons.history,
                  title: 'Még nincs befejezett rendelés',
                  subtitle: 'A korábbi munkáid itt fognak megjelenni',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: mockPastRequests.length,
                  itemBuilder: (_, i) {
                    final req = mockPastRequests[i];
                    final proName = req.professionalId != null
                        ? mockProfessionals
                            .firstWhere((p) => p.id == req.professionalId,
                                orElse: () => mockProfessionals.first)
                            .name
                        : null;
                    return RequestCard(
                      request: req,
                      professionalName: proName,
                      onRate: req.status == RequestStatus.completed
                          ? () => _showRateDialog(context, proName ?? '')
                          : null,
                    );
                  },
                ),
        ],
      ),
    );
  }

  void _showRateDialog(BuildContext context, String proName) {
    int stars = 5;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Értékeld: $proName'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () => setState(() => stars = i + 1),
                    child: Icon(
                      i < stars ? Icons.star : Icons.star_border,
                      color: AppColors.warning,
                      size: 36,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const TextField(
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Vélemény írása (opcionális)...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Mégse'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Köszönjük az értékelésed! ⭐')),
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary),
              child: const Text('Beküldés',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 20),
            Text(title,
                style: AppTextStyles.h5
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle,
                style: AppTextStyles.body
                    .copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary),
                child: Text(actionLabel!,
                    style: const TextStyle(color: Colors.white)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
