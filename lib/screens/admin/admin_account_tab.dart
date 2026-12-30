import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class AdminAccountTab extends StatelessWidget {
  const AdminAccountTab({super.key});

  Future<void> _showOperationalSettingsModal(BuildContext context) async {
    final state = KlinikOtoScope.of(context);
    final settings = state.settings;
    final hoursCtrl = TextEditingController(text: settings.openHoursText);
    final waCtrl = TextEditingController(text: settings.adminContactWhatsapp);
    final capCtrl = TextEditingController(
      text: settings.maxCapacityPerSlot.toString(),
    );
    String? err;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengaturan Operasional Bengkel',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jam Operasional',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextField(controller: hoursCtrl),
                  const SizedBox(height: 12),
                  const Text(
                    'WhatsApp Petugas Bengkel',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: waCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Maksimal Unit per Slot Jam',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: capCtrl,
                    keyboardType: TextInputType.number,
                  ),
                  if (err != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      err!,
                      style: const TextStyle(
                        color: AppColors.redText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final cap = int.tryParse(capCtrl.text.trim());
                      if (cap == null || cap < 1 || cap > 20) {
                        setModalState(
                          () => err = 'Kapasitas slot harus antara 1 - 20.',
                        );
                        return;
                      }
                      state.updateWorkshopSettings(
                        openHoursText: hoursCtrl.text.trim(),
                        adminContactWhatsapp: waCtrl.text.trim(),
                        maxCapacityPerSlot: cap,
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Simpan Pengaturan'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showAddMechanicDialog(BuildContext context) async {
    final state = KlinikOtoScope.of(context);
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Nama Mekanik'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Contoh: Mas Doni'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                final updated = List<String>.from(state.settings.mechanics)
                  ..add(name);
                state.updateWorkshopSettings(mechanics: updated);
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final state = KlinikOtoScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Petugas Mode?'),
        content: const Text(
          'Kamu akan kembali ke halaman Masuk ke Akun.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.redText),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      state.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final user = state.currentUser!;
    final settings = state.settings;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PENGATURAN BENGKEL',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Akun & Operasional',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Admin Identity Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        color: AppColors.darkBg,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.email,
                          style: const TextStyle(
                            color: Color(0xFFB5B8C0),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Material(
              color: AppColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      settings.isOpen
                          ? Icons.storefront_rounded
                          : Icons.lock_clock_rounded,
                      color: settings.isOpen
                          ? AppColors.greenText
                          : AppColors.redText,
                    ),
                    title: const Text(
                      'Status Bengkel (Buka / Tutup)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      settings.isOpen
                          ? 'Menerima booking pelanggan'
                          : 'Bengkel tutup sementara',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: settings.isOpen,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.greenText,
                    onChanged: (_) => state.toggleWorkshopOpen(),
                  ),
                  const Divider(color: AppColors.divider, height: 1),
                  ListTile(
                    leading: const Icon(Icons.access_time_rounded),
                    title: const Text(
                      'Jam & Kapasitas Slot',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${settings.openHoursText} • Maks ${settings.maxCapacityPerSlot} unit/slot',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showOperationalSettingsModal(context),
                  ),
                  const Divider(color: AppColors.divider, height: 1),
                  ListTile(
                    leading: const Icon(Icons.support_agent_rounded),
                    title: const Text(
                      'Kontak WhatsApp Bengkel',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      settings.adminContactWhatsapp,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showOperationalSettingsModal(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            // Mechanics Master Data
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Mekanik',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddMechanicDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Tambah'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.goldDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: settings.mechanics.map((m) {
                      return Chip(
                        label: Text(
                          m,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: AppColors.pageBg,
                        deleteIcon: settings.mechanics.length > 1
                            ? const Icon(Icons.close_rounded, size: 16)
                            : null,
                        onDeleted: settings.mechanics.length > 1
                            ? () {
                                final updated = List<String>.from(
                                  settings.mechanics,
                                )..remove(m);
                                state.updateWorkshopSettings(
                                  mechanics: updated,
                                );
                              }
                            : null,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _confirmLogout(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: AppColors.redText,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Keluar',
                      style: TextStyle(
                        color: AppColors.redText,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
