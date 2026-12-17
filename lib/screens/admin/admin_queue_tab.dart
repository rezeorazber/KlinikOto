import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

enum _QueueFilter { all, waiting, working }

class AdminQueueTab extends StatefulWidget {
  const AdminQueueTab({super.key});

  @override
  State<AdminQueueTab> createState() => _AdminQueueTabState();
}

class _AdminQueueTabState extends State<AdminQueueTab> {
  _QueueFilter _filter = _QueueFilter.all;

  Future<void> _showRejectDialog(Booking booking) async {
    final state = KlinikOtoScope.of(context);
    final reasonCtrl = TextEditingController();
    String? err;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Tolak Antrean ${booking.queueNumber}?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Masukkan alasan penolakan untuk ${booking.customerNameSnapshot}:',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: reasonCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Slot jam penuh / suku cadang kosong',
                    ),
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
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (reasonCtrl.text.trim().isEmpty) {
                      setDialogState(
                        () => err = 'Alasan penolakan wajib diisi.',
                      );
                      return;
                    }
                    state.adminRejectBooking(
                      bookingId: booking.id,
                      reason: reasonCtrl.text,
                    );
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.redText,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(100, 40),
                  ),
                  child: const Text('Tolak'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showAcceptAndAssignDialog(Booking booking) async {
    final state = KlinikOtoScope.of(context);
    final mechanics = state.settings.mechanics;
    String selectedMechanic = mechanics.isNotEmpty
        ? mechanics.first
        : 'Mas Budi';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Terima & Cek Unit'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${booking.customerNameSnapshot} • ${booking.vehicleNameSnapshot}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pilih Mekanik Penanggung Jawab:',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedMechanic,
                    items: mechanics
                        .map(
                          (m) => DropdownMenuItem(value: m, child: Text(m)),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedMechanic = val);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    state.adminAcceptAndInspect(
                      bookingId: booking.id,
                      mechanicName: selectedMechanic,
                    );
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkBg,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(120, 40),
                  ),
                  child: const Text('Terima & Cek'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showAdditionalRequestModal(Booking booking) async {
    final state = KlinikOtoScope.of(context);
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final durCtrl = TextEditingController(text: '20');
    final reasonCtrl = TextEditingController();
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
                      'Ajukan Tambahan (${booking.queueNumber})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Permintaan akan tampil di Tracking Servis pelanggan untuk disetujui/ditolak.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Nama Sparepart / Tindakan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Ganti V-Belt Original',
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
                                'Tambahan Biaya (Rp)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: priceCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  hintText: '125000',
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
                                'Est. Durasi (menit)',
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
                    const SizedBox(height: 12),
                    const Text(
                      'Alasan / Hasil Pengecekan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: reasonCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: V-belt sudah retak dan aus parah',
                      ),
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
                        final price = int.tryParse(priceCtrl.text.trim());
                        final dur = int.tryParse(durCtrl.text.trim()) ?? 20;
                        if (nameCtrl.text.trim().isEmpty) {
                          setModalState(
                            () => err = 'Nama sparepart/tindakan wajib diisi.',
                          );
                          return;
                        }
                        if (price == null || price <= 0) {
                          setModalState(() => err = 'Nominal biaya tidak valid.');
                          return;
                        }
                        state.adminRequestAdditionalItem(
                          bookingId: booking.id,
                          itemName: nameCtrl.text,
                          price: price,
                          durationMinutes: dur,
                          reasonNote: reasonCtrl.text,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Permintaan tambahan dikirim ke pelanggan.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Kirim Permintaan ke Pelanggan'),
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

  Future<void> _showFinalInvoiceModal(Booking booking) async {
    final state = KlinikOtoScope.of(context);
    final totalCtrl = TextEditingController(
      text: booking.estimatedTotal.toString(),
    );
    final noteCtrl = TextEditingController();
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
                      'Nota Akhir • ${booking.bookingCode}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${booking.customerNameSnapshot} — ${booking.vehicleNameSnapshot}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.pageBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          for (final item in booking.approvedItems)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.itemName,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Text(
                                    Formatters.rupiah(item.priceSnapshot),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Total Biaya Final (Rp)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: totalCtrl,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Catatan Pengerjaan (Opsional)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: noteCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Servis selesai, kondisi motor prima.',
                      ),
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
                        final finalAmount = int.tryParse(totalCtrl.text.trim());
                        if (finalAmount == null || finalAmount < 0) {
                          setModalState(() => err = 'Nominal final tidak valid.');
                          return;
                        }
                        state.adminCompleteBooking(
                          bookingId: booking.id,
                          finalTotal: finalAmount,
                          finalNote: noteCtrl.text,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Servis selesai! Nota akhir dikirim ke pelanggan.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Selesaikan & Terbitkan Nota'),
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
    final waiting = state.adminWaitingBookings;
    final working = state.adminInWorkBookings;
    final allQueue = state.adminActiveQueueBookings;
    final isOpen = state.settings.isOpen;

    final displayed = switch (_filter) {
      _QueueFilter.all => allQueue,
      _QueueFilter.waiting => waiting,
      _QueueFilter.working => working,
    };

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DASHBOARD BENGKEL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Antrean Hari Ini',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Admin Mode',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: state.toggleWorkshopOpen,
                      child: StatusBadge(
                        label: isOpen ? 'Buka' : 'Tutup',
                        bgColor: isOpen ? AppColors.greenBg : AppColors.redBg,
                        textColor: isOpen
                            ? AppColors.greenText
                            : AppColors.redText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Summary Cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.darkBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sedang Dikerjakan',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFFB5B8C0),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${working.length} Unit',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Menunggu Antrean',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${waiting.length} Unit',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _QueueFilterPill(
                  label: 'Semua (${allQueue.length})',
                  selected: _filter == _QueueFilter.all,
                  onTap: () => setState(() => _filter = _QueueFilter.all),
                ),
                const SizedBox(width: 8),
                _QueueFilterPill(
                  label: 'Menunggu (${waiting.length})',
                  selected: _filter == _QueueFilter.waiting,
                  onTap: () => setState(() => _filter = _QueueFilter.waiting),
                ),
                const SizedBox(width: 8),
                _QueueFilterPill(
                  label: 'Dikerjakan (${working.length})',
                  selected: _filter == _QueueFilter.working,
                  onTap: () => setState(() => _filter = _QueueFilter.working),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Queue Cards
          Expanded(
            child: displayed.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada antrean pada filter ini.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: displayed.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final b = displayed[index];
                      return _AdminQueueCard(
                        booking: b,
                        onReject: () => _showRejectDialog(b),
                        onAccept: () => _showAcceptAndAssignDialog(b),
                        onStartWork: () => state.adminStartWork(b.id),
                        onRequestAdditional: () =>
                            _showAdditionalRequestModal(b),
                        onComplete: () => _showFinalInvoiceModal(b),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _QueueFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _QueueFilterPill({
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

class _AdminQueueCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onReject;
  final VoidCallback onAccept;
  final VoidCallback onStartWork;
  final VoidCallback onRequestAdditional;
  final VoidCallback onComplete;

  const _AdminQueueCard({
    required this.booking,
    required this.onReject,
    required this.onAccept,
    required this.onStartWork,
    required this.onRequestAdditional,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${booking.queueNumber} • ${booking.plateNumberSnapshot}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              StatusBadge.fromBookingStatus(booking.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${booking.customerNameSnapshot} — ${booking.vehicleNameSnapshot}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${booking.serviceSummary} • Jam ${booking.scheduledSlot} WIB • Est. ${Formatters.rupiah(booking.estimatedTotal)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (booking.mechanicName != null) ...[
            const SizedBox(height: 4),
            Text(
              'Mekanik: ${booking.mechanicName}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          if (booking.complaintNote != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.pageBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Keluhan: "${booking.complaintNote}"',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          if (booking.pendingAdditionalItems.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Menunggu persetujuan pelanggan (${booking.pendingAdditionalItems.length} item tambahan)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.amberText,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Action buttons per status
          if (booking.status == BookingStatus.waiting)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkBg,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Terima & Cek Unit'),
                  ),
                ),
              ],
            )
          else if (booking.status == BookingStatus.inspecting ||
              booking.status == BookingStatus.confirmed)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRequestAdditional,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('+ Sparepart'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: onStartWork,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkBg,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Mulai Kerjakan'),
                  ),
                ),
              ],
            )
          else if (booking.status == BookingStatus.inProgress)
            Row(
              children: [
                OutlinedButton(
                  onPressed: onRequestAdditional,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('+ Sparepart'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onComplete,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Selesaikan & Input Nota Akhir'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
