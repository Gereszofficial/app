import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/request_provider.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';
import '../../../widgets/primary_button.dart';

class ScheduledRequestScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String categoryName;

  const ScheduledRequestScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  ConsumerState<ScheduledRequestScreen> createState() =>
      _ScheduledRequestScreenState();
}

class _ScheduledRequestScreenState
    extends ConsumerState<ScheduledRequestScreen> {
  final _descCtrl = TextEditingController();
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  int? _selectedSlot;
  bool _submitted = false;

  // Random slots that are "booked" (gray)
  final _bookedSlots = {1, 3, 6};

  final _slots = [
    '08:00', '10:00', '12:00', '14:00', '16:00', '18:00', '20:00',
  ];

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kérlek írd le a problémát!')),
      );
      return;
    }
    if (_selectedDay == null || _selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Válassz napot és időpontot!')),
      );
      return;
    }

    final slot = _slots[_selectedSlot!].split(':');
    final scheduled = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
      int.parse(slot[0]),
      int.parse(slot[1]),
    );

    ref.read(requestProvider.notifier).scheduleRequest(
          categoryId: widget.categoryId,
          categoryName: widget.categoryName,
          description: _descCtrl.text.trim(),
          scheduledAt: scheduled,
        );

    ref.read(notificationProvider.notifier).show(
          'Kérésed elküldve! 📅',
          'A szakember 1 órán belül visszajelz.',
        );

    setState(() => _submitted = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _ConfirmationScreen(onBack: () => context.go('/customer'));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(widget.categoryName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Foglalj időpontot', style: AppTextStyles.h4),
            const SizedBox(height: 6),
            Text(
              'Válassz napot és időpontot',
              style: AppTextStyles.body
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),

            // Description
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Írd le röviden, miben segíthetünk...',
              ),
            ),
            const SizedBox(height: 24),

            // Calendar
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: TableCalendar(
                firstDay: DateTime.now(),
                lastDay: DateTime.now().add(const Duration(days: 60)),
                focusedDay: _focusedDay,
                selectedDayPredicate: (d) =>
                    _selectedDay != null && isSameDay(d, _selectedDay!),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                    _selectedSlot = null;
                  });
                },
                calendarStyle: const CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  weekendTextStyle:
                      TextStyle(color: AppColors.danger),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: AppTextStyles.bodySemiBold,
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (_selectedDay != null) ...[
              Text('Elérhető időpontok', style: AppTextStyles.bodySemiBold),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _slots.asMap().entries.map((e) {
                  final i = e.key;
                  final time = e.value;
                  final isBooked = _bookedSlots.contains(i);
                  final isSelected = _selectedSlot == i;

                  return GestureDetector(
                    onTap: isBooked ? null : () {
                      setState(() => _selectedSlot = i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: isBooked
                            ? AppColors.surface
                            : isSelected
                                ? AppColors.primary
                                : AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isBooked
                              ? AppColors.border
                              : isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                        ),
                      ),
                      child: Text(
                        isBooked ? '$time (foglalt)' : time,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isBooked
                              ? AppColors.textMuted
                              : isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
            ],

            PrimaryButton(
              label: 'Kérés elküldése',
              icon: Icons.send,
              onPressed: _submit,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ConfirmationScreen extends StatelessWidget {
  final VoidCallback onBack;
  const _ConfirmationScreen({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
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
                    curve: Curves.elasticOut,
                    duration: 600.ms,
                  ),
              const SizedBox(height: 28),
              Text('Kérésed elküldve! 🎉',
                  style: AppTextStyles.h3,
                  textAlign: TextAlign.center)
                  .animate()
                  .fadeIn(delay: 200.ms),
              const SizedBox(height: 12),
              Text(
                'A szakember 1 órán belül visszajelz\nés megerősíti a foglalást.',
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: onBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 48, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Vissza a főoldalra',
                    style: TextStyle(color: Colors.white)),
              ).animate().fadeIn(delay: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
