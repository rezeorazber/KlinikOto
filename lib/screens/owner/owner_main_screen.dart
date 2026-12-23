import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../admin/admin_reports_tab.dart';

class OwnerMainScreen extends StatefulWidget {
  const OwnerMainScreen({super.key});

  @override
  State<OwnerMainScreen> createState() => _OwnerMainScreenState();
}

class _OwnerMainScreenState extends State<OwnerMainScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const AdminReportsTab(), // pakai ulang laporan yang sudah ada
      const _OwnerAccountTab(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.cardBg,
        indicatorColor: AppColors.goldLight,
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded, color: AppColors.goldDark),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.goldDark),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}

class _OwnerAccountTab extends StatelessWidget {
  const _OwnerAccountTab();

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final user = state.currentUser!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OWNER MODE',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              user.fullName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            Text(user.email, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: state.logout,
              icon: const Icon(Icons.logout_rounded, color: AppColors.redText),
              label: const Text('Keluar', style: TextStyle(color: AppColors.redText)),
            ),
          ],
        ),
      ),
    );
  }
}
