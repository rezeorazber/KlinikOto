import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class OwnerAuditTab extends StatelessWidget {
  const OwnerAuditTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final auditBookings = state.allBookingsSorted.where((b) {
      return b.status == BookingStatus.completed ||
          b.status == BookingStatus.rejected ||
          b.status == BookingStatus.cancelled;
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AUDIT TRANSAKSI',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Transaksi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${auditBookings.length} Data',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (auditBookings.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'Belum ada riwayat transaksi selesai, ditolak, atau dibatalkan.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              ...auditBookings.map((b) => _AuditBookingCard(booking: b)),
          ],
        ),
      ),
    );
  }
}

class _AuditBookingCard extends StatelessWidget {
  final Booking booking;

  const _AuditBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final hasRejectionReason = booking.status == BookingStatus.rejected &&
        (booking.rejectionReason?.trim().isNotEmpty ?? false);
    final hasFinalNote = booking.status == BookingStatus.completed &&
        (booking.finalNote?.trim().isNotEmpty ?? false);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
                booking.bookingCode,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              StatusBadge.fromBookingStatus(booking.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${booking.customerNameSnapshot} • ${booking.vehicleNameSnapshot} (${booking.plateNumberSnapshot})',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${Formatters.shortDate(booking.scheduledDate)} • ${booking.scheduledSlot}'
            '${booking.mechanicName != null ? ' • Mekanik: ${booking.mechanicName}' : ''}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  booking.serviceSummary,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                Formatters.rupiah(booking.displayTotal),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (hasRejectionReason) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.redBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Alasan penolakan: ${booking.rejectionReason!.trim()}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.redText,
                ),
              ),
            ),
          ],
          if (hasFinalNote) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.pageBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Catatan: ${booking.finalNote!.trim()}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
