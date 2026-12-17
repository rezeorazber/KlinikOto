import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final vehicles = state.currentUserVehicles;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        title: const Text('Kelola Garasi'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => showVehicleFormModal(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.goldDark,
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: vehicles.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppColors.goldLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.two_wheeler_rounded,
                        size: 40,
                        color: AppColors.goldDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Garasi Masih Kosong',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tambahkan sepeda motor kamu agar proses booking servis lebih cepat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => showVehicleFormModal(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tambah Kendaraan Pertama'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vehicles.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final v = vehicles[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: v.isPrimary ? AppColors.darkBg : AppColors.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: v.isPrimary ? AppColors.darkBg : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: v.isPrimary
                                  ? AppColors.gold
                                  : AppColors.pageBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              v.isPrimary ? 'KENDARAAN UTAMA' : 'TERSIMPAN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: v.isPrimary
                                    ? AppColors.darkBg
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: v.isPrimary
                                  ? AppColors.darkSurface
                                  : AppColors.pageBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: v.isPrimary
                                    ? Colors.white12
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              v.plateNumber,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: v.isPrimary
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        v.modelName,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: v.isPrimary
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tahun ${v.year} • Odometer ${Formatters.numberWithDot(v.odometerKm)} km',
                        style: TextStyle(
                          fontSize: 13,
                          color: v.isPrimary
                              ? const Color(0xFFB5B8C0)
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          if (!v.isPrimary)
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => state.setPrimaryVehicle(v.id),
                                child: const Text('Jadikan Utama'),
                              ),
                            ),
                          if (!v.isPrimary) const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () =>
                                showVehicleFormModal(context, existing: v),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: v.isPrimary
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              side: BorderSide(
                                color: v.isPrimary
                                    ? Colors.white24
                                    : AppColors.border,
                              ),
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Ubah'),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {
                              final err = state.deleteVehicle(v.id);
                              if (err != null) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text(err)));
                              }
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: v.isPrimary
                                  ? const Color(0xFFFCA5A5)
                                  : AppColors.redText,
                            ),
                            tooltip: 'Hapus kendaraan',
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

Future<void> showVehicleFormModal(
  BuildContext context, {
  Vehicle? existing,
}) async {
  final state = KlinikOtoScope.of(context);
  final modelCtrl = TextEditingController(text: existing?.modelName ?? '');
  final yearCtrl = TextEditingController(
    text: existing != null ? existing.year.toString() : '2024',
  );
  final odoCtrl = TextEditingController(
    text: existing != null ? existing.odometerKm.toString() : '10000',
  );
  final plateCtrl = TextEditingController(text: existing?.plateNumber ?? '');
  bool makePrimary = existing?.isPrimary ?? state.currentUserVehicles.isEmpty;
  String? errorText;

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
                    existing == null ? 'Tambah Kendaraan' : 'Ubah Kendaraan',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Model Kendaraan',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: modelCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Honda Vario 160 ABS',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Plat Nomor',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: plateCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: AB 4521 XY',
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
                              'Tahun',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: yearCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: '2024',
                              ),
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
                              'Odometer (km)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: odoCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: '12450',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (existing == null) ...[
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: makePrimary,
                      activeColor: AppColors.gold,
                      title: const Text(
                        'Jadikan kendaraan utama',
                        style: TextStyle(fontSize: 13),
                      ),
                      onChanged: (val) =>
                          setModalState(() => makePrimary = val ?? false),
                    ),
                  ],
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: AppColors.redText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final model = modelCtrl.text.trim();
                      final plate = plateCtrl.text.trim();
                      final year = int.tryParse(yearCtrl.text.trim());
                      final odo = int.tryParse(odoCtrl.text.trim());
                      if (model.isEmpty || plate.isEmpty) {
                        setModalState(
                          () => errorText = 'Model dan plat nomor wajib diisi.',
                        );
                        return;
                      }
                      if (year == null || year < 1980 || year > 2030) {
                        setModalState(() => errorText = 'Tahun tidak valid.');
                        return;
                      }
                      if (odo == null || odo < 0) {
                        setModalState(() => errorText = 'Odometer tidak valid.');
                        return;
                      }
                      if (existing == null) {
                        state.addVehicle(
                          modelName: model,
                          year: year,
                          odometerKm: odo,
                          plateNumber: plate,
                          makePrimary: makePrimary,
                        );
                      } else {
                        state.updateVehicle(
                          vehicleId: existing.id,
                          modelName: model,
                          year: year,
                          odometerKm: odo,
                          plateNumber: plate,
                        );
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(
                      existing == null
                          ? 'Simpan Kendaraan'
                          : 'Perbarui Kendaraan',
                    ),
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
