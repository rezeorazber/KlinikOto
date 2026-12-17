import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'booking_screen.dart';
import 'history_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(
        onGoToBooking: () => setState(() => _tabIndex = 1),
      ),
      BookingScreen(
        onBookedNavigateHome: () => setState(() => _tabIndex = 2),
      ),
      const HistoryTab(),
      const ProfileTab(),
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
              icon: Icon(Icons.home_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.goldDark),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.calendar_month_outlined,
                color: AppColors.textMuted,
              ),
              selectedIcon: Icon(
                Icons.calendar_month_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Booking',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded, color: AppColors.textMuted),
              selectedIcon: Icon(
                Icons.history_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: AppColors.textMuted),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: AppColors.goldDark,
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
