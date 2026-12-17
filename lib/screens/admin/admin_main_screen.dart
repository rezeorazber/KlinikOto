import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'admin_account_tab.dart';
import 'admin_catalog_tab.dart';
import 'admin_queue_tab.dart';
import 'admin_reports_tab.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [
      AdminQueueTab(),
      AdminCatalogTab(),
      AdminReportsTab(),
      AdminAccountTab(),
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
              icon: Icon(Icons.list_alt_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(
                Icons.list_alt_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Antrean',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.inventory_2_outlined,
                color: AppColors.textMuted,
              ),
              selectedIcon: Icon(
                Icons.inventory_2_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Katalog',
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
