import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'owner_account_tab.dart';
import 'owner_audit_tab.dart';
import 'owner_overview_tab.dart';
import 'owner_reports_tab.dart';

class OwnerMainScreen extends StatefulWidget {
  const OwnerMainScreen({super.key});

  @override
  State<OwnerMainScreen> createState() => _OwnerMainScreenState();
}

class _OwnerMainScreenState extends State<OwnerMainScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [
      OwnerOverviewTab(),
      OwnerReportsTab(),
      OwnerAuditTab(),
      OwnerAccountTab(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.cardBg,
          indicatorColor: AppColors.goldLight,
          selectedIndex: _tabIndex,
          onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.goldDark : AppColors.textMuted,
            );
          }),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(
                Icons.dashboard_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Ringkasan',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(
                Icons.bar_chart_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Laporan',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.receipt_long_outlined,
                color: AppColors.textMuted,
              ),
              selectedIcon: Icon(
                Icons.receipt_long_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Audit',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: AppColors.textMuted),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Akun',
            ),
          ],
        ),
      ),
    );
  }
}
