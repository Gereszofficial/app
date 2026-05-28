import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/service_request.dart';
import '../../providers/notification_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';

class IncomingRequestSheet extends ConsumerStatefulWidget {
  final ServiceRequest request;
  const IncomingRequestSheet({super.key, required this.request});

  @override
  ConsumerState<IncomingRequestSheet> createState() =>
      _IncomingRequestSheetState();
}

class _IncomingRequestSheetState extends ConsumerState<IncomingRequestSheet> {
  static const _totalSeconds = 30;
  int _remaining = _totalSeconds;
  Timer? _timer;
  bool _showTimePicker = false;
  DateTime? _suggestedDate;
  int? _suggestedSlot;

  final _slots = ['09:00', '11:00', '14:00', '16:00'];

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        _timer?.cancel();
        _autoDecline();
      }
    });
  }

  void _autoDecline() {
    ref.read(notificationProvider.notifier).show(
          'Kérés lejárt',
          'A kérés egy másik szakemberhez került.',
        );
    if (mounted) Navigator.pop(context);
  }

  void _accept() {
    _timer?.cancel();
    HapticFeedback.heavyImpact();
    ref.read(notificationProvider.notifier).show(
          'Megrendelés elfogadva! 🎉',
          'Az ügyfél értesítést kapott, indulhatsz!',
        );
    Navigator.pop(context);
    context.push('/professional/active');
  }

  void _decline() {
    _timer?.cancel();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;
    final progress = _remaining / _totalSeconds;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: SafeArea(
        top: false,
        child: _showTimePicker
            ? _TimeSuggestionPicker(
                slots: _slots,
                selectedDate: _suggestedDate,
                selectedSlot: _suggestedSlot,
                onDateSelected: (d) =>
                    setState(() => _suggestedDate = d),
                onSlotSelected: (s) =>
                    setState(() => _suggestedSlot = s),
                onSend: () {
                  _timer?.cancel();
                  ref.read(notificationProvider.notifier).show(
                        'Időpont javaslat elküldve ✓',
                        'Az ügyfél értesítést kapott a javaslatodról.',
                      );
                  Navigator.pop(context);
                },
                onBack: () => setState(() => _showTimePicker = false),
              )
            : _MainContent(
                request: req,
                remaining: _remaining,
                progress: progress,
                onAccept: _accept,
                onSuggestTime: () =>
                    setState(() => _showTimePicker = true),
                onDecline: _decline,
              ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  final ServiceRequest request;
  final int remaining;
  final double progress;
  final VoidCallback onAccept;
  final VoidCallback onSuggestTime;
  final VoidCallback onDecline;

  const _MainContent({
    required this.request,
    required this.remaining,
    required this.progress,
    required this.onAccept,
    required this.onSuggestTime,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final urgencyLabel = switch (request.urgency) {
      UrgencyLevel.rightNow => '🚨 Azonnal kell',
      UrgencyLevel.withinHour => '⚡ Egy órán belül',
      UrgencyLevel.flexible => '🕐 Rugalmas',
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Drag handle
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        // Header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.notifications_active,
                      color: AppColors.danger, size: 16),
                  SizedBox(width: 6),
                  Text(
                    '🚨 Új kérés!',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Countdown circle
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 3,
                    backgroundColor: AppColors.border,
                    color: remaining > 10
                        ? AppColors.warning
                        : AppColors.danger,
                  ),
                ),
                Text(
                  '$remaining',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: remaining > 10
                        ? AppColors.warning
                        : AppColors.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Customer info
        Row(
          children: [
            CircleAvatar(
              backgroundImage: request.customerAvatarUrl != null
                  ? NetworkImage(request.customerAvatarUrl!)
                  : null,
              radius: 28,
              backgroundColor: AppColors.surface,
              child: request.customerAvatarUrl == null
                  ? const Icon(Icons.person)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.customerName ?? 'Ügyfél',
                    style: AppTextStyles.bodySemiBold,
                  ),
                  Text(request.categoryName,
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 13, color: AppColors.primary),
                    Text(
                      '1.4 km',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  urgencyLabel,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Description
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            request.description,
            style: AppTextStyles.body,
          ),
        ),
        const SizedBox(height: 20),

        // Three action buttons
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: onAccept,
            icon: const Icon(Icons.check_circle, size: 20),
            label: const Text('Elfogadom most'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ).animate().fadeIn().slideY(begin: 0.2, end: 0),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: onSuggestTime,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: const Text('Másik időpontot ajánlok'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.warning,
              side: const BorderSide(color: AppColors.warning, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ).animate().fadeIn(delay: 80.ms).slideY(begin: 0.2, end: 0, delay: 80.ms),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: onDecline,
            icon: const Icon(Icons.close, size: 18),
            label: const Text('Elutasítom'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ).animate().fadeIn(delay: 160.ms).slideY(begin: 0.2, end: 0, delay: 160.ms),
      ],
    );
  }
}

class _TimeSuggestionPicker extends StatelessWidget {
  final List<String> slots;
  final DateTime? selectedDate;
  final int? selectedSlot;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onSlotSelected;
  final VoidCallback onSend;
  final VoidCallback onBack;

  const _TimeSuggestionPicker({
    required this.slots,
    required this.selectedDate,
    required this.selectedSlot,
    required this.onDateSelected,
    required this.onSlotSelected,
    required this.onSend,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final dayAfter = DateTime.now().add(const Duration(days: 2));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            ),
            Text('Ajánlott időpont', style: AppTextStyles.h5),
          ],
        ),
        const SizedBox(height: 12),
        Text('Válassz napot:', style: AppTextStyles.bodySemiBold),
        const SizedBox(height: 10),
        Row(
          children: [tomorrow, dayAfter].map((d) {
            final isSelected = selectedDate != null &&
                selectedDate!.day == d.day &&
                selectedDate!.month == d.month;
            final label =
                d.day == tomorrow.day ? 'Holnap' : 'Holnapután';
            final sub = '${d.month}. ${d.day}.';
            return Expanded(
              child: GestureDetector(
                onTap: () => onDateSelected(d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          )),
                      Text(sub,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text('Időpont:', style: AppTextStyles.bodySemiBold),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: slots.asMap().entries.map((e) {
            final isSelected = selectedSlot == e.key;
            return GestureDetector(
              onTap: () => onSlotSelected(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  e.value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: onSend,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Javaslat küldése',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
