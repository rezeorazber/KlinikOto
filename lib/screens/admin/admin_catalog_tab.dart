import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminCatalogTab extends StatelessWidget {
  const AdminCatalogTab({super.key});

  Future<void> _showServiceModal(
    BuildContext context, {
    ServiceItem? existing,
  }) async {
    final state = KlinikOtoScope.of(context);
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(
      text: existing?.category ?? 'Servis Rutin',
    );
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.toString() : '',
    );
    final durCtrl = TextEditingController(
      text: existing != null ? existing.durationMinutes.toString() : '30',
    );
    bool isPopular = existing?.isPopular ?? false;
    bool isActive = existing?.isActive ?? true;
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null
                          ? 'Tambah Paket Layanan'
                          : 'Ubah Paket Layanan',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Nama Layanan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Servis Rutin Injeksi',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Kategori',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: catCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Servis Rutin / Ganti Oli',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Harga (Rp)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: priceCtrl,
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Durasi (menit)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: durCtrl,
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Tampilkan di Layanan Populer',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: isPopular,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.gold,
                      onChanged: (v) => setModalState(() => isPopular = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Layanan Aktif',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: isActive,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.gold,
                      onChanged: (v) => setModalState(() => isActive = v),
                    ),
                    if (err != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        err!,
                        style: const TextStyle(
                          color: AppColors.redText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () {
                        final price = int.tryParse(priceCtrl.text.trim());
                        final dur = int.tryParse(durCtrl.text.trim());
                        if (nameCtrl.text.trim().isEmpty ||
                            catCtrl.text.trim().isEmpty) {
                          setModalState(
                            () => err = 'Nama dan kategori wajib diisi.',
                          );
                          return;
                        }
                        if (price == null || price <= 0) {
                          setModalState(() => err = 'Harga tidak valid.');
                          return;
                        }
                        if (dur == null || dur <= 0) {
                          setModalState(() => err = 'Durasi tidak valid.');
                          return;
                        }
                        state.saveService(
                          serviceId: existing?.id,
                          name: nameCtrl.text,
                          category: catCtrl.text,
                          price: price,
                          durationMinutes: dur,
                          isPopular: isPopular,
                          isActive: isActive,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Simpan Layanan'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final services = state.allServices;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KATALOG LAYANAN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Paket & Harga Servis',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showServiceModal(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.darkBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Slot Harian & Kapasitas',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Slot: ${state.settings.dailySlots.join(', ')}',
                        style: const TextStyle(
                          color: Color(0xFFB5B8C0),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  StatusBadge(
                    label: 'Maks ${state.settings.maxCapacityPerSlot} unit/slot',
                    bgColor: AppColors.goldLight,
                    textColor: AppColors.amberText,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: services.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final srv = services[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  srv.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (srv.isPopular)
                                  const StatusBadge(
                                    label: 'Populer',
                                    bgColor: AppColors.amberBg,
                                    textColor: AppColors.amberText,
                                  ),
                                if (!srv.isActive)
                                  const StatusBadge(
                                    label: 'Nonaktif',
                                    bgColor: AppColors.redBg,
                                    textColor: AppColors.redText,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${srv.category} • Est. ${srv.durationMinutes} menit • ${Formatters.rupiah(srv.price)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            _showServiceModal(context, existing: srv),
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: 'Ubah',
                      ),
                      IconButton(
                        onPressed: () => state.deleteService(srv.id),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: AppColors.redText,
                        ),
                        tooltip: 'Hapus',
                      ),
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
