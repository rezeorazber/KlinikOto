import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import 'garage_screen.dart';
import 'tracking_screen.dart';

class BookingScreen extends StatefulWidget {
  final String? preselectedServiceId;
  final bool showBackButton;
  final VoidCallback? onBookedNavigateHome;

  const BookingScreen({
    super.key,
    this.preselectedServiceId,
    this.showBackButton = false,
    this.onBookedNavigateHome,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String? _selectedVehicleId;
  final Set<String> _selectedServiceIds = {};
  late DateTime _selectedDate;
  String? _selectedSlot;
  final _complaintCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    if (widget.preselectedServiceId != null) {
      _selectedServiceIds.add(widget.preselectedServiceId!);
    }
  }

  @override
  void didUpdateWidget(covariant BookingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.preselectedServiceId != null &&
        widget.preselectedServiceId != oldWidget.preselectedServiceId) {
      setState(() {
        _selectedServiceIds.add(widget.preselectedServiceId!);
      });
    }
  }

  @override
  void dispose() {
    _complaintCtrl.dispose();
    super.dispose();
  }

  List<DateTime> _availableDates() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(5, (i) => today.add(Duration(days: i)));
  }

  Future<void> _pickVehicle(List<Vehicle> vehicles) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pilih Kendaraan',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      showVehicleFormModal(context);
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.goldDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final v in vehicles)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.two_wheeler_rounded,
                    color: v.id == _selectedVehicleId
                        ? AppColors.goldDark
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    v.modelName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${v.plateNumber} • Tahun ${v.year}'),
                  trailing: v.id == _selectedVehicleId
                      ? const Icon(Icons.check_circle, color: AppColors.gold)
                      : null,
                  onTap: () {
                    setState(() => _selectedVehicleId = v.id);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitBooking(
    KlinikOtoState state,
    Vehicle? activeVehicle,
    List<ServiceItem> selectedServices,
  ) async {
    if (_isSubmitting || activeVehicle == null || _selectedSlot == null) {
      return;
    }
    setState(() => _isSubmitting = true);

    final result = state.createBooking(
      vehicle: activeVehicle,
      selectedServices: selectedServices,
      scheduledDate: _selectedDate,
      scheduledSlot: _selectedSlot!,
      complaintNote: _complaintCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }

    final booking = result.booking!;
    _selectedServiceIds.clear();
    _complaintCtrl.clear();
    _selectedSlot = null;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.greenText),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Booking Terkirim!',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pesanan kamu sudah masuk ke antrean bengkel dan menunggu konfirmasi admin.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.darkBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'KODE BOOKING',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                  ),
                  Text(
                    booking.bookingCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nomor Antrean: ${booking.queueNumber}',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (widget.showBackButton) {
                Navigator.pop(context);
              } else {
                widget.onBookedNavigateHome?.call();
              }
            },
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TrackingScreen(bookingId: booking.id),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(120, 42),
            ),
            child: const Text('Pantau Servis'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final vehicles = state.currentUserVehicles;
    final services = state.activeServices;
    final dates = _availableDates();
    final today = DateTime.now();

    Vehicle? activeVehicle;
    if (vehicles.isNotEmpty) {
      activeVehicle = vehicles.firstWhere(
        (v) => v.id == _selectedVehicleId,
        orElse: () => state.primaryVehicle ?? vehicles.first,
      );
      _selectedVehicleId = activeVehicle.id;
    }

    final selectedServices = services
        .where((s) => _selectedServiceIds.contains(s.id))
        .toList();
    final totalCost = selectedServices.fold<int>(0, (sum, s) => sum + s.price);

    // Clear selected slot if it became unavailable
    if (_selectedSlot != null &&
        !state.isSlotAvailable(_selectedDate, _selectedSlot!)) {
      _selectedSlot = null;
    }

    final canConfirm =
        state.settings.isOpen &&
        activeVehicle != null &&
        selectedServices.isNotEmpty &&
        _selectedSlot != null &&
        !_isSubmitting;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBackButton,
        title: const Text('Booking Servis'),
      ),
      body: Column(
        children: [
          if (!state.settings.isOpen)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.redBg,
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.redText,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Bengkel sedang Tutup. Pemesanan baru sementara dinonaktifkan.',
                      style: TextStyle(
                        color: AppColors.redText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Pilih Kendaraan
                  const _SectionTitle('1. Pilih Kendaraan'),
                  const SizedBox(height: 8),
                  if (activeVehicle == null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Belum ada kendaraan di garasi.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => showVehicleFormModal(context),
                            child: const Text(
                              'Tambah',
                              style: TextStyle(
                                color: AppColors.goldDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${activeVehicle.modelName} • ${activeVehicle.plateNumber}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _pickVehicle(vehicles),
                            child: const Text(
                              'Ganti',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),
                  // 2. Pilih Paket Layanan
                  const _SectionTitle('2. Pilih Paket Layanan'),
                  const SizedBox(height: 8),
                  for (final srv in services) ...[
                    Builder(
                      builder: (context) {
                        final selected = _selectedServiceIds.contains(srv.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setState(() {
                                if (selected) {
                                  _selectedServiceIds.remove(srv.id);
                                } else {
                                  _selectedServiceIds.add(srv.id);
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.goldLight
                                    : AppColors.cardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.goldBorder
                                      : AppColors.border,
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.gold
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.gold
                                            : AppColors.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 15,
                                            color: AppColors.darkBg,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          srv.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Est. ${srv.durationMinutes} menit',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Formatters.rupiah(srv.price),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 12),
                  // 3. Tanggal & Slot Jam Kedatangan
                  const _SectionTitle('3. Tanggal & Slot Jam Kedatangan'),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: dates.map((d) {
                        final isSelected =
                            d.year == _selectedDate.year &&
                            d.month == _selectedDate.month &&
                            d.day == _selectedDate.day;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(Formatters.chipDateLabel(d, today)),
                            selected: isSelected,
                            showCheckmark: false,
                            selectedColor: AppColors.darkBg,
                            backgroundColor: AppColors.cardBg,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.darkBg
                                  : AppColors.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            onSelected: (_) {
                              setState(() {
                                _selectedDate = d;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.settings.dailySlots.map((slot) {
                      final available = state.isSlotAvailable(
                        _selectedDate,
                        slot,
                      );
                      final bookedCount = state.slotBookedCount(
                        _selectedDate,
                        slot,
                      );
                      final isSelected = _selectedSlot == slot && available;
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: available
                            ? () => setState(() => _selectedSlot = slot)
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: !available
                                ? const Color(0xFFEEEFF2)
                                : isSelected
                                ? AppColors.darkBg
                                : AppColors.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.darkBg
                                  : AppColors.border,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                slot,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: !available
                                      ? AppColors.textMuted
                                      : isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                  decoration: !available
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              if (!available)
                                const Text(
                                  'Penuh / Lewat',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: AppColors.textMuted,
                                  ),
                                )
                              else
                                Text(
                                  'Sisa ${state.settings.maxCapacityPerSlot - bookedCount}',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: isSelected
                                        ? AppColors.gold
                                        : AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),
                  // 4. Catatan Keluhan (Opsional)
                  const _SectionTitle('4. Catatan Keluhan (Opsional)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _complaintCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      fillColor: AppColors.cardBg,
                      hintText: 'Tarikan awal agak gredek saat pagi hari...',
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Sticky Footer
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Estimasi Total (${selectedServices.length} Layanan)',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      Formatters.rupiah(totalCost),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: canConfirm
                      ? () => _submitBooking(
                          state,
                          activeVehicle,
                          selectedServices,
                        )
                      : null,
                  child: Text(
                    _isSubmitting ? 'Memproses...' : 'Konfirmasi Booking',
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

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}
