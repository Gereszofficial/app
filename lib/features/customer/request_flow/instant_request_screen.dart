import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/mock_professionals.dart';
import '../../../models/service_request.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/request_provider.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';
import '../../../widgets/animated_pulse.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/secondary_button.dart';

enum _Step { form, searching, accepted }

class InstantRequestScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String categoryName;

  const InstantRequestScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  ConsumerState<InstantRequestScreen> createState() =>
      _InstantRequestScreenState();
}

class _InstantRequestScreenState extends ConsumerState<InstantRequestScreen> {
  _Step _step = _Step.form;
  final _descCtrl = TextEditingController();
  UrgencyLevel _urgency = UrgencyLevel.withinHour;
  Timer? _searchTimer;
  int _nearbyCount = 3;

  @override
  void dispose() {
    _descCtrl.dispose();
    _searchTimer?.cancel();
    super.dispose();
  }

  void _startSearch() {
    if (_descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kérlek írd le a problémát!')),
      );
      return;
    }
    HapticFeedback.mediumImpact();

    ref.read(requestProvider.notifier).startSearch(
          categoryId: widget.categoryId,
          categoryName: widget.categoryName,
          description: _descCtrl.text.trim(),
          urgency: _urgency,
        );

    setState(() => _step = _Step.searching);

    // Simulate 4–6 seconds search, then auto-accept
    final delay = 4000 + (DateTime.now().millisecond % 2000);
    _searchTimer = Timer(Duration(milliseconds: delay), () {
      if (!mounted) return;
      HapticFeedback.heavyImpact();

      // Always accept with Kovács Béla for reliable demo
      ref.read(requestProvider.notifier).acceptByProfessional('pro-001');

      ref.read(notificationProvider.notifier).show(
            'Kovács Béla elfogadta a kérésed! 🎉',
            'Villanyszerelő · ~15 perc múlva ott van',
          );

      setState(() {
        _nearbyCount = 3;
        _step = _Step.accepted;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _step == _Step.form
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              title: Text(widget.categoryName),
            )
          : null,
      body: switch (_step) {
        _Step.form => _FormStep(
            descCtrl: _descCtrl,
            urgency: _urgency,
            onUrgencyChanged: (v) => setState(() => _urgency = v),
            onSubmit: _startSearch,
          ),
        _Step.searching => _SearchingStep(
            nearbyCount: _nearbyCount,
            onCancel: () {
              _searchTimer?.cancel();
              ref.read(requestProvider.notifier).cancelRequest();
              context.pop();
            },
          ),
        _Step.accepted => _AcceptedStep(
            onTrack: () => context.pushReplacement('/customer/request/tracking'),
          ),
      },
    );
  }
}

// ─── Step 1: Form ────────────────────────────────────────────────────────────

class _FormStep extends StatelessWidget {
  final TextEditingController descCtrl;
  final UrgencyLevel urgency;
  final ValueChanged<UrgencyLevel> onUrgencyChanged;
  final VoidCallback onSubmit;

  const _FormStep({
    required this.descCtrl,
    required this.urgency,
    required this.onUrgencyChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Írd le a problémát', style: AppTextStyles.h4),
          const SizedBox(height: 6),
          Text(
            'Minél pontosabb, annál jobb az egyezés',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),

          TextField(
            controller: descCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText:
                  'Pl. A nappaliban három aljzat nem működik, kiolvadt a biztosíték...',
            ),
          ),
          const SizedBox(height: 24),

          Text('Sürgősség', style: AppTextStyles.bodySemiBold),
          const SizedBox(height: 12),
          ...UrgencyLevel.values.map((u) => _UrgencyTile(
                level: u,
                selected: urgency == u,
                onTap: () => onUrgencyChanged(u),
              )),
          const SizedBox(height: 24),

          // Photo placeholder
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.border, style: BorderStyle.solid),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      color: AppColors.textMuted, size: 28),
                  SizedBox(width: 10),
                  Text('Fotó hozzáadása (opcionális)',
                      style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          PrimaryButton(
            label: 'Szakember keresése',
            icon: Icons.search,
            color: AppColors.accent,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

class _UrgencyTile extends StatelessWidget {
  final UrgencyLevel level;
  final bool selected;
  final VoidCallback onTap;

  const _UrgencyTile({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (emoji, label, sub) = switch (level) {
      UrgencyLevel.flexible => ('🕐', 'Bármikor', 'Rugalmas időzítés'),
      UrgencyLevel.withinHour => ('⚡', 'Egy órán belül', 'Minél hamarabb'),
      UrgencyLevel.rightNow => ('🚨', 'Most azonnal', 'Sürgős, azonnal kell'),
    };
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withOpacity(0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppTextStyles.bodySemiBold.copyWith(
                        color: selected
                            ? AppColors.accent
                            : AppColors.textPrimary,
                      )),
                  Text(sub, style: AppTextStyles.caption),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle,
                  color: AppColors.accent, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Step 2: Searching animation ─────────────────────────────────────────────

class _SearchingStep extends StatelessWidget {
  final int nearbyCount;
  final VoidCallback onCancel;

  const _SearchingStep({required this.nearbyCount, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          AnimatedPulse(size: 160, color: AppColors.accent)
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.05, 1.05),
                duration: 900.ms,
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 40),
          Text('Keressük a szakembereket...',
              style: AppTextStyles.h4,
              textAlign: TextAlign.center)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fadeIn(duration: 800.ms)
              .then()
              .fadeOut(duration: 800.ms),
          const SizedBox(height: 12),
          Text(
            '$nearbyCount szakember a közeledben kapta meg a kérést',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const LinearProgressIndicator(
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation(AppColors.accent),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1500.ms),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SecondaryButton(
              label: 'Mégse',
              onPressed: onCancel,
              borderColor: AppColors.border,
              foregroundColor: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Step 3: Accepted ────────────────────────────────────────────────────────

class _AcceptedStep extends StatelessWidget {
  final VoidCallback onTrack;

  const _AcceptedStep({required this.onTrack});

  @override
  Widget build(BuildContext context) {
    final pro = mockProfessionals.firstWhere((p) => p.id == 'pro-001');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            // Success icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle,
                  color: AppColors.success, size: 60),
            )
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 300.ms),
            const SizedBox(height: 24),
            Text(
              '${pro.name} elfogadta\na kérésed! 🎉',
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0, delay: 200.ms),
            const SizedBox(height: 24),

            // Pro card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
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
                        Text(pro.name, style: AppTextStyles.bodySemiBold),
                        Text(pro.categoryName, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        '⏱ ~15 perc',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Úton van',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms),

            const Spacer(),

            PrimaryButton(
              label: 'Követem az útját',
              icon: Icons.map_outlined,
              color: AppColors.primary,
              onPressed: onTrack,
            ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3, end: 0, delay: 600.ms),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Üzenet küldése',
              icon: Icons.chat_outlined,
              onPressed: () => context.push('/chat/pro-001'),
            ).animate().fadeIn(delay: 700.ms),
          ],
        ),
      ),
    );
  }
}
