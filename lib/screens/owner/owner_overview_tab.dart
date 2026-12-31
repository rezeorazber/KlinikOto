import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class OwnerOverviewTab extends StatefulWidget {
  const OwnerOverviewTab({super.key});

  @override
  State<OwnerOverviewTab> createState() => _OwnerOverviewTabState();
}

class _OwnerOverviewTabState extends State<OwnerOverviewTab> {
  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  final TextEditingController _expenseController = TextEditingController();
  String _selectedMonth = KlinikOtoState.monthKey(DateTime.now());
  bool _syncedInitial = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_syncedInitial) {
      final state = KlinikOtoScope.of(context);
      final months = state.availableMonths;
      if (months.isNotEmpty && !months.contains(_selectedMonth)) {
        _selectedMonth = months.first;
      }
      final expense = state.operationalExpenseForMonth(_selectedMonth);
      _expenseController.text = expense == 0 ? '' : expense.toString();
      _syncedInitial = true;
    }
  }

  @override
  void dispose() {
    _expenseController.dispose();
    super.dispose();
  }

  void _selectMonth(String month, KlinikOtoState state) {
    setState(() {
      _selectedMonth = month;
      final expense = state.operationalExpenseForMonth(month);
      _expenseController.text = expense == 0 ? '' : expense.toString();
    });
  }

  String _formatMonthLabel(String monthKey) {
    final parts = monthKey.split('-');
    if (parts.length != 2) return monthKey;
    final year = parts[0];
    final monthNum = int.tryParse(parts[1]);
    if (monthNum == null || monthNum < 1 || monthNum > 12) return monthKey;
    return '${_monthNames[monthNum - 1]} $year';
  }

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final months = state.availableMonths;
    final activeMonth =
        months.contains(_selectedMonth) ? _selectedMonth : months.first;
    final activeIndex = months.indexOf(activeMonth);
    final canGoOlder = activeIndex < months.length - 1;
    final canGoNewer = activeIndex > 0;

    final completed = state.completedBookingsForMonth(activeMonth);
    final grossRevenue = state.completedGrossRevenueForMonth(activeMonth);
    final netRevenue = state.netRevenueForMonth(activeMonth);
    final totalCompleted = completed.length;
    final avgTransaction =
        totalCompleted == 0 ? 0 : grossRevenue ~/ totalCompleted;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OWNER OVERVIEW',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Ringkasan Keuangan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            // Picker riwayat bulan + tombol prev/next
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: canGoOlder
                        ? () => _selectMonth(months[activeIndex + 1], state)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'Bulan sebelumnya',
                    visualDensity: VisualDensity.compact,
                  ),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: activeMonth,
                        isExpanded: true,
                        alignment: Alignment.center,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        items: months.map((m) {
                          return DropdownMenuItem<String>(
                            value: m,
                            child: Center(child: Text(_formatMonthLabel(m))),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            _selectMonth(val, state);
                          }
                        },
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: canGoNewer
                        ? () => _selectMonth(months[activeIndex - 1], state)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'Bulan berikutnya',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    title: 'Pendapatan Kotor',
                    value: Formatters.rupiah(grossRevenue),
                    dark: true,
                    valueColor: AppColors.gold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    title: 'Estimasi Penghasilan Bersih',
                    value: Formatters.rupiah(netRevenue),
                    valueColor: AppColors.greenText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    title: 'Total Servis Selesai',
                    value: '$totalCompleted Unit',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    title: 'Rata-rata Nilai Transaksi',
                    value: Formatters.rupiah(avgTransaction),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Biaya Operasional (${_formatMonthLabel(activeMonth)})',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Masukkan estimasi biaya operasional bulan terpilih untuk menghitung penghasilan bersih.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _expenseController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      prefixText: 'Rp ',
                      hintText: '0',
                      isDense: true,
                    ),
                    onChanged: (val) {
                      final amount = int.tryParse(val) ?? 0;
                      state.setMonthlyOperationalExpense(activeMonth, amount);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              'Riwayat Bulanan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.of(context).size.width - 34,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          color: AppColors.pageBg,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: const Row(
                            children: [
                              SizedBox(
                                width: 78,
                                child: Text(
                                  'Bulan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 105,
                                child: Text(
                                  'Pendapatan Kotor',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 105,
                                child: Text(
                                  'Biaya Ops',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 105,
                                child: Text(
                                  'Bersih',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 46,
                                child: Text(
                                  'Unit',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        ...months.map((m) {
                          final isSelected = m == activeMonth;
                          final rowGross =
                              state.completedGrossRevenueForMonth(m);
                          final rowExpense = state.operationalExpenseForMonth(m);
                          final rowNet = state.netRevenueForMonth(m);
                          final rowUnits =
                              state.completedBookingsForMonth(m).length;

                          return InkWell(
                            onTap: () => _selectMonth(m, state),
                            child: Container(
                              color: isSelected
                                  ? AppColors.goldLight
                                  : Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 78,
                                    child: Text(
                                      _formatMonthLabel(m),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: isSelected
                                            ? AppColors.goldDark
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 105,
                                    child: Text(
                                      Formatters.rupiah(rowGross),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 105,
                                    child: Text(
                                      Formatters.rupiah(rowExpense),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 105,
                                    child: Text(
                                      Formatters.rupiah(rowNet),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.greenText,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 46,
                                    child: Text(
                                      '$rowUnits',
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final bool dark;
  final Color? valueColor;

  const _KpiCard({
    required this.title,
    required this.value,
    this.dark = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkBg : AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: dark ? null : Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: dark ? const Color(0xFFB5B8C0) : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: valueColor ??
                  (dark ? AppColors.gold : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
