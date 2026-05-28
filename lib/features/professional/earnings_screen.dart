import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';

class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bevételek'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Heti'),
            Tab(text: 'Havi'),
            Tab(text: 'Éves'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          _EarningsView(period: 'week'),
          _EarningsView(period: 'month'),
          _EarningsView(period: 'year'),
        ],
      ),
    );
  }
}

class _EarningsView extends StatelessWidget {
  final String period;
  const _EarningsView({required this.period});

  @override
  Widget build(BuildContext context) {
    final (total, jobs, avg, bars) = _data(period);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards
          Row(
            children: [
              _SummaryCard(
                  label: 'Összes bevétel',
                  value: '$total Ft',
                  icon: Icons.account_balance_wallet,
                  color: AppColors.success),
              const SizedBox(width: 12),
              _SummaryCard(
                  label: 'Elvégzett munkák',
                  value: '$jobs',
                  icon: Icons.check_circle,
                  color: AppColors.primary),
              const SizedBox(width: 12),
              _SummaryCard(
                  label: 'Átlag/munka',
                  value: '$avg Ft',
                  icon: Icons.trending_up,
                  color: AppColors.accent),
            ],
          ),
          const SizedBox(height: 24),

          // Chart
          Text('Bevétel grafikonja', style: AppTextStyles.bodySemiBold),
          const SizedBox(height: 16),
          Container(
            height: 200,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                    blurRadius: 8,
                    offset: Offset(0, 2),
                    color: AppColors.cardShadow)
              ],
            ),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (bars.reduce((a, b) => a > b ? a : b) * 1.3),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) => Text(
                        _bottomLabel(period, v.toInt()),
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                barGroups: bars.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value,
                        color: AppColors.primary,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Transactions list
          Text('Munkák', style: AppTextStyles.bodySemiBold),
          const SizedBox(height: 12),
          ..._transactions(period).map((t) => _TransactionTile(tx: t)),
        ],
      ),
    );
  }

  String _bottomLabel(String period, int idx) {
    if (period == 'week') {
      return ['H', 'K', 'Sze', 'Cs', 'P', 'Szo', 'V'][idx % 7];
    }
    if (period == 'month') return '${idx + 1}.';
    return ['Jan', 'Feb', 'Már', 'Ápr', 'Máj', 'Jún',
        'Júl', 'Aug', 'Szep', 'Okt', 'Nov', 'Dec'][idx % 12];
  }

  (String, int, String, List<double>) _data(String period) {
    switch (period) {
      case 'week':
        return (
          '68 500',
          7,
          '9 785',
          [8000, 12000, 6000, 15000, 9000, 14000, 4500],
        );
      case 'month':
        return (
          '287 000',
          31,
          '9 258',
          [65000, 58000, 72000, 92000],
        );
      default:
        return (
          '3 240 000',
          342,
          '9 474',
          [240000, 210000, 280000, 310000, 290000, 320000,
           240000, 260000, 300000, 330000, 280000, 180000],
        );
    }
  }

  List<_Tx> _transactions(String period) {
    return [
      _Tx('Hibajavítás — Tóth Márton', 'Ma, 09:15', '12 000'),
      _Tx('Lámpaszerelés — Kiss Éva', 'Ma, 14:30', '8 000'),
      _Tx('Aljzat csere — Varga Péter', 'Tegnap, 11:00', '15 000'),
      _Tx('Villanyóra csere — Molnár Anna', '2024. 11. 20.', '25 000'),
      _Tx('Biztosíték — Horváth József', '2024. 11. 19.', '7 500'),
    ];
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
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
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textMuted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _Tx {
  final String title;
  final String date;
  final String amount;
  const _Tx(this.title, this.date, this.amount);
}

class _TransactionTile extends StatelessWidget {
  final _Tx tx;
  const _TransactionTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.payments_outlined,
                color: AppColors.success, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title,
                    style: AppTextStyles.bodySemiBold.copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(tx.date, style: AppTextStyles.caption),
              ],
            ),
          ),
          Text(
            '+${tx.amount} Ft',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}
