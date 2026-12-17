import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class TrackingScreen extends StatelessWidget {
  final String bookingId;

  const TrackingScreen({super.key, required this.bookingId});

  int _activeStageIndex(BookingStatus status) {
    switch (status) {
      case BookingStatus.waiting:
        return -1;
      case BookingStatus.confirmed:
        return 0;
      case BookingStatus.inspecting:
        return 1;
      case BookingStatus.inProgress:
        return 2;
      case BookingStatus.completed:
        return 3;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final booking = state.getBookingById(bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tracking Servis')),
        body: const Center(child: Text('Data booking tidak ditemukan.')),
      );
    }

    final pendingAdditionals = booking.pendingAdditionalItems;
    final activeIdx = _activeStageIndex(booking.status);

    final stages = [
      (
        status: BookingStatus.confirmed,
        title: 'Booking Dikonfirmasi',
        defaultDesc: 'Jadwal servis disetujui admin',
      ),
      (
        status: BookingStatus.inspecting,
        title: 'Pengecekan Awal',
        defaultDesc: 'Kondisi motor diperiksa mekanik',
      ),
      (
        status: BookingStatus.inProgress,
        title: 'Sedang Dikerjakan',
        defaultDesc: booking.serviceSummary,
      ),
      (
        status: BookingStatus.completed,
        title: 'Selesai',
        defaultDesc: 'Menunggu pengerjaan selesai',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(title: const Text('Tracking Servis')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dark Booking Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.darkBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.gold,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.receipt_long_rounded,
                                color: AppColors.darkBg,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'KODE BOOKING',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  booking.bookingCode,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(color: Colors.white12, height: 1),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                booking.vehicleNameSnapshot,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Text(
                                'Antrean ${booking.queueNumber}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Status alerts for waiting / rejected / cancelled
                  if (booking.status == BookingStatus.waiting) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.orangeBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.orangeText.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                color: AppColors.orangeText,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Menunggu Konfirmasi Admin',
                                  style: TextStyle(
                                    color: AppColors.orangeText,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Jadwal kedatangan ${Formatters.shortDate(booking.scheduledDate)} pukul ${booking.scheduledSlot} WIB sedang ditinjau admin.',
                            style: const TextStyle(
                              color: AppColors.orangeText,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Batalkan Booking?'),
                                  content: const Text(
                                    'Booking yang dibatalkan tidak akan diproses oleh bengkel.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Tidak'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text(
                                        'Batalkan',
                                        style: TextStyle(
                                          color: AppColors.redText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true && context.mounted) {
                                state.cancelBookingByCustomer(booking.id);
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.redText,
                              side: const BorderSide(color: AppColors.redText),
                              backgroundColor: Colors.white,
                              minimumSize: const Size(0, 36),
                            ),
                            child: const Text('Batalkan Booking'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (booking.status == BookingStatus.rejected ||
                      booking.status == BookingStatus.cancelled) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.redBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.status == BookingStatus.rejected
                                ? 'Booking Ditolak'
                                : 'Booking Dibatalkan',
                            style: const TextStyle(
                              color: AppColors.redText,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          if (booking.rejectionReason != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Alasan: ${booking.rejectionReason}',
                              style: const TextStyle(
                                color: AppColors.redText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // Pending Additional Sparepart / Action Approval Card (FR-APP-01)
                  if (pendingAdditionals.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.goldLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.gold,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.amberText,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Butuh Persetujuan Tambahan',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.amberText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Mekanik menemukan komponen yang perlu diganti/ditindaklanjuti:',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final item in pendingAdditionals) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.goldBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.itemName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '+ ${Formatters.rupiah(item.priceSnapshot)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                          color: AppColors.amberText,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (item.reasonNote != null &&
                                      item.reasonNote!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      item.reasonNote!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () =>
                                              state.respondAdditionalItem(
                                            bookingId: booking.id,
                                            itemId: item.id,
                                            approve: false,
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AppColors.redText,
                                            side: const BorderSide(
                                              color: AppColors.border,
                                            ),
                                            minimumSize: const Size(0, 38),
                                          ),
                                          child: const Text('Tolak'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () =>
                                              state.respondAdditionalItem(
                                            bookingId: booking.id,
                                            itemId: item.id,
                                            approve: true,
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            minimumSize: const Size(0, 38),
                                          ),
                                          child: const Text('Setujui'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Text(
                    'Progres servis',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4-step vertical stepper
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: List.generate(stages.length, (i) {
                        final st = stages[i];
                        BookingLog? stageLog;
                        for (final l in booking.logs.reversed) {
                          if (l.stage == st.status) {
                            stageLog = l;
                            break;
                          }
                        }

                        final isDone =
                            booking.status == BookingStatus.completed ||
                            (activeIdx > i);
                        final isCurrent =
                            booking.status != BookingStatus.completed &&
                            activeIdx == i;
                        final isLast = i == stages.length - 1;

                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? AppColors.greenBg
                                          : isCurrent
                                          ? AppColors.goldLight
                                          : AppColors.pageBg,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isDone
                                            ? AppColors.greenText
                                            : isCurrent
                                            ? AppColors.gold
                                            : AppColors.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      isDone
                                          ? Icons.check_rounded
                                          : isCurrent
                                          ? Icons.build_rounded
                                          : Icons.circle_outlined,
                                      size: 15,
                                      color: isDone
                                          ? AppColors.greenText
                                          : isCurrent
                                          ? AppColors.goldDark
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                  if (!isLast)
                                    Expanded(
                                      child: Container(
                                        width: 2,
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 4,
                                        ),
                                        color: isDone
                                            ? AppColors.greenText.withValues(
                                                alpha: 0.4,
                                              )
                                            : AppColors.border,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    bottom: isLast ? 0 : 18,
                                    top: 2,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              st.title,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: (isDone || isCurrent)
                                                    ? AppColors.textPrimary
                                                    : AppColors.textMuted,
                                              ),
                                            ),
                                          ),
                                          if (isCurrent)
                                            const StatusBadge(
                                              label: 'Aktif',
                                              bgColor: AppColors.amberBg,
                                              textColor: AppColors.amberText,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        stageLog != null
                                            ? '${Formatters.timeHm(stageLog.timestamp)} • ${stageLog.note}'
                                            : st.defaultDesc,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: (isDone || isCurrent)
                                              ? AppColors.textSecondary
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'Rincian biaya',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        for (final item in booking.approvedItems) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.itemName,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      if (item.isAdditional) ...[
                                        const SizedBox(width: 6),
                                        const StatusBadge(
                                          label: 'Tambahan',
                                          bgColor: AppColors.greenBg,
                                          textColor: AppColors.greenText,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Text(
                                  Formatters.rupiah(item.priceSnapshot),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Divider(color: AppColors.divider),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              booking.status == BookingStatus.completed
                                  ? 'Total akhir (Nota Final)'
                                  : 'Total estimasi',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              Formatters.rupiah(booking.displayTotal),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        if (booking.finalNote != null &&
                            booking.finalNote!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.pageBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Catatan bengkel: ${booking.finalNote}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          // Sticky bottom Contact Admin section
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            decoration: const BoxDecoration(
              color: AppColors.cardBg,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => showContactAdminSheet(
                      context,
                      bookingCode: booking.bookingCode,
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    label: const Text('Hubungi Admin Bengkel'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 46),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ada pertanyaan tentang servis motormu?',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
