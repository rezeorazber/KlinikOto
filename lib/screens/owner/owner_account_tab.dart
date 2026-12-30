import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class OwnerAccountTab extends StatelessWidget {
  const OwnerAccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final user = state.currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OWNER MODE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              user.fullName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (user.whatsappNumber.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                user.whatsappNumber,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: state.logout,
              icon: const Icon(Icons.logout_rounded, color: AppColors.redText),
              label: const Text(
                'Keluar',
                style: TextStyle(color: AppColors.redText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
