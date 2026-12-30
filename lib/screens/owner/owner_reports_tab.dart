import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

enum _OwnerReportPeriod { today, last7Days, month, all }

class OwnerReportsTab extends StatefulWidget {
  const OwnerReportsTab({super.key});

  @override
  State<OwnerReportsTab> createState() => _OwnerReportsTabState();
}

class _OwnerReportsTabState extends State<OwnerReportsTab> {
  _OwnerReportPeriod _period = _OwnerReportPeriod.all;

  bool _matchesPeriod(DateTime scheduledDate, DateTime now) {
    final dateOnly = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
    );
    final todayOnly = DateTime(now.year, now.month, now.day);

    switch (_period) {
      case _OwnerReportPeriod.today:
        return dateOnly == todayOnly;
      case _OwnerReportPeriod.last7Days:
        final diff = todayOnly.difference(dateOnly).inDays;
        return diff >= 0 && diff < 7;
      case _OwnerReportPeriod.month:
        return scheduledDate.year == now.year &&
            scheduledDate.month == now.month;
      case _OwnerReportPeriod.all:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final now = DateTime.now();

    final completed = state.completedBookings
        .where((b) => _matchesPeriod(b.scheduledDate, now))
        .toList();

    final Map<String, int> serviceCounts = {};
    for (final b in completed) {
      for (final item in b.approvedItems) {
        serviceCounts[item.itemName] = (serviceCounts[item.itemName] ?? 0) + 1;
      }
    }
    final topServices = serviceCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxServiceFreq = topServices.isEmpty ? 1 : topServices.first.value;

    final Map<String, int> mechanicCounts = {};
    for (final b in completed) {
      final mechanic = (b.mechanicName?.trim().isNotEmpty ?? false)
          ? b.mechanicName!.trim()
          : 'Belum Ditentukan';
      mechanicCounts[mechanic] = (mechanicCounts[mechanic] ?? 0) + 1;
    }
    final topMechanics = mechanicCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxMechanicFreq =
        topMechanics.isEmpty ? 1 : topMechanics.first.value;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'LAPORAN OWNER',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Performa Layanan & Mekanik',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _PeriodChip(
                    label: 'Hari ini',
                    selected: _period == _OwnerReportPeriod.today,
                    onTap: () =>
                        setState(() => _period = _OwnerReportPeriod.today),
                  ),
                  const SizedBox(width: 8),
                  _PeriodChip(
                    label: '7 Hari',
                    selected: _period == _OwnerReportPeriod.last7Days,
                    onTap: () =>
                        setState(() => _period = _OwnerReportPeriod.last7Days),
                  ),
                  const SizedBox(width: 8),
                  _PeriodChip(
                    label: 'Bulan ini',
                    selected: _period == _OwnerReportPeriod.month,
                    onTap: () =>
                        setState(() => _period = _OwnerReportPeriod.month),
                  ),
                  const SizedBox(width: 8),
                  _PeriodChip(
                    label: 'Semua',
                    selected: _period == _OwnerReportPeriod.all,
                    onTap: () =>
                        setState(() => _period = _OwnerReportPeriod.all),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Layanan Terlaris',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _FrequencyCard(
              emptyText: 'Belum ada layanan selesai pada periode ini.',
              entries: topServices.take(5).toList(),
              maxFreq: maxServiceFreq,
              unitLabel: 'x',
              barColor: AppColors.gold,
            ),
            const SizedBox(height: 20),
            const Text(
              'Jumlah Servis per Mekanik',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _FrequencyCard(
              emptyText: 'Belum ada data mekanik pada periode ini.',
              entries: topMechanics,
              maxFreq: maxMechanicFreq,
              unitLabel: ' Servis',
              barColor: AppColors.darkBg,
            ),
          ],
        ),
      ),
    );
  }
}

class _FrequencyCard extends StatelessWidget {
  final String emptyText;
  final List<MapEntry<String, int>> entries;
  final int maxFreq;
  final String unitLabel;
  final Color barColor;

  const _FrequencyCard({
    required this.emptyText,
    required this.entries,
    required this.maxFreq,
    required this.unitLabel,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: entries.isEmpty
          ? Text(
              emptyText,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              children: entries.map((entry) {
                final ratio = maxFreq == 0 ? 0.0 : entry.value / maxFreq;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${entry.value}$unitLabel',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                          backgroundColor: AppColors.pageBg,
                          valueColor: AlwaysStoppedAnimation(barColor),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkBg : AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.darkBg : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
