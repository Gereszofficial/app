import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  final Map<DateTime, List<_Appt>> _events = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _events[DateTime(now.year, now.month, now.day)] = [
      _Appt('09:00', 'Tóth Márton', 'Hibajavítás', AppColors.primary),
      _Appt('14:00', 'Kiss Éva', 'Aljzat csere', AppColors.accent),
    ];
    _events[DateTime(now.year, now.month, now.day + 1)] = [
      _Appt('10:00', 'Horváth Péter', 'Villanyóra csere', AppColors.warning),
    ];
    _events[DateTime(now.year, now.month, now.day + 3)] = [
      _Appt('11:00', 'Varga Zsuzsa', 'Lámpaszerelés', AppColors.primary),
      _Appt('16:00', 'Molnár Bence', 'Biztosíték', AppColors.success),
    ];
    _events[DateTime(now.year, now.month, now.day + 5)] = [
      _Appt('08:00', 'Fekete Anna', 'Konnektorcsere', AppColors.primaryLight),
    ];
  }

  List<_Appt> _eventsFor(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final day = _selectedDay ?? DateTime.now();
    final dayEvents = _eventsFor(day);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Naptár'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Elérhetőség hozzáadása',
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Elérhetőség beállítása'),
                content: const Text(
                    'Ezen a felületen jelölheted be, mikor vagy elérhető új foglalásokra.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Bezárás'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar<_Appt>(
            firstDay: DateTime.now().subtract(const Duration(days: 30)),
            lastDay: DateTime.now().add(const Duration(days: 90)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (d) =>
                _selectedDay != null && isSameDay(d, _selectedDay!),
            eventLoader: _eventsFor,
            onDaySelected: (selected, focused) => setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
            }),
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(
                  color: AppColors.primary, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(
                  color: AppColors.primaryLight, shape: BoxShape.circle),
              markerDecoration: BoxDecoration(
                  color: AppColors.accent, shape: BoxShape.circle),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: AppTextStyles.bodySemiBold,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: dayEvents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_available,
                            size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text('Nincs foglalás ezen a napon',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.textMuted)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: dayEvents.length,
                    itemBuilder: (_, i) {
                      final a = dayEvents[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: a.color.withOpacity(0.3)),
                          boxShadow: const [
                            BoxShadow(
                                blurRadius: 6,
                                offset: Offset(0, 2),
                                color: AppColors.cardShadow)
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 50,
                              decoration: BoxDecoration(
                                color: a.color,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.customerName,
                                      style: AppTextStyles.bodySemiBold),
                                  const SizedBox(height: 4),
                                  Text(a.service,
                                      style: AppTextStyles.caption),
                                ],
                              ),
                            ),
                            Text(a.time,
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: a.color)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Appt {
  final String time;
  final String customerName;
  final String service;
  final Color color;
  const _Appt(this.time, this.customerName, this.service, this.color);
}
