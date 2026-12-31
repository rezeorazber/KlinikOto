import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/models.dart';

class KlinikOtoScope extends InheritedNotifier<KlinikOtoState> {
  const KlinikOtoScope({
    super.key,
    required KlinikOtoState state,
    required super.child,
  }) : super(notifier: state);

  static KlinikOtoState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<KlinikOtoScope>();
    assert(scope != null, 'KlinikOtoScope not found in widget tree');
    return scope!.notifier!;
  }
}

class KlinikOtoState extends ChangeNotifier {
  final List<UserAccount> _users = [];
  final List<Vehicle> _vehicles = [];
  final List<ServiceItem> _services = [];
  final List<Booking> _bookings = [];
  final Map<String, int> _monthlyOperationalExpenses = {};
  late WorkshopSettings _settings;

  UserAccount? _currentUser;
  int _idCounter = 100;
  int _bookingSeq = 90;
  int _queueSeq = 5;

  KlinikOtoState() {
    _seedInitialData();
  }

  String _nextId(String prefix) {
    _idCounter++;
    return '${prefix}_$_idCounter';
  }

  static String hashPassword(String raw) {
    // Simple deterministic salted hash for local MVP credential verification
    final bytes = utf8.encode('klinikoto_v1:$raw');
    int h1 = 0x811c9dc5;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
    }
    return 'ko_${h1.toRadixString(16).padLeft(8, '0')}_${raw.length}';
  }

  void _seedInitialData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _settings = const WorkshopSettings(
      isOpen: true,
      dailySlots: ['09:00', '10:30', '13:00', '15:00'],
      maxCapacityPerSlot: 2,
      adminContactWhatsapp: '0811-2233-4455',
      openHoursText: '08:00 - 17:00 WIB',
      mechanics: ['Mas Budi', 'Mas Rian', 'Mas Agus'],
    );

    final user1 = UserAccount(
      id: 'usr_1',
      role: UserRole.customer,
      fullName: 'User',
      whatsappNumber: '081234567890',
      email: 'user@gmail.com',
      passwordHash: hashPassword('password'),
      notifEnabled: true,
      createdAt: today.subtract(const Duration(days: 60)),
    );

    final user2 = UserAccount(
      id: 'usr_2',
      role: UserRole.customer,
      fullName: 'User 2',
      whatsappNumber: '085612345678',
      email: 'user2@gmail.com',
      passwordHash: hashPassword('password'),
      notifEnabled: true,
      createdAt: today.subtract(const Duration(days: 30)),
    );

    final user3 = UserAccount(
      id: 'usr_3',
      role: UserRole.customer,
      fullName: 'User 3',
      whatsappNumber: '081398765432',
      email: 'user3@gmail.com',
      passwordHash: hashPassword('password'),
      notifEnabled: true,
      createdAt: today.subtract(const Duration(days: 20)),
    );

    final admin = UserAccount(
      id: 'usr_admin',
      role: UserRole.admin,
      fullName: 'Admin',
      whatsappNumber: '081122334455',
      email: 'admin@gmail.com',
      passwordHash: hashPassword('password'),
      notifEnabled: true,
      createdAt: today.subtract(const Duration(days: 90)),
    );
    final owner = UserAccount(
    id: 'usr_owner',
    role: UserRole.owner,
    fullName: 'Owner',
    whatsappNumber: '081100001111',
    email: 'owner@gmail.com',
    passwordHash: hashPassword('password'),
    notifEnabled: true,
    createdAt: today.subtract(const Duration(days: 120)),
    );



    _users.addAll([user1, user2, user3, admin, owner]);

    _vehicles.addAll([
      const Vehicle(
        id: 'veh_1',
        userId: 'usr_1',
        modelName: 'Honda Vario 160 ABS',
        year: 2024,
        odometerKm: 12450,
        plateNumber: 'AB 4521 XY',
        isPrimary: true,
      ),
      const Vehicle(
        id: 'veh_2',
        userId: 'usr_1',
        modelName: 'Yamaha Mio M3',
        year: 2021,
        odometerKm: 24100,
        plateNumber: 'AB 3108 XZ',
        isPrimary: false,
      ),
      const Vehicle(
        id: 'veh_3',
        userId: 'usr_2',
        modelName: 'Yamaha NMAX 155',
        year: 2023,
        odometerKm: 15200,
        plateNumber: 'AB 2910 KQ',
        isPrimary: true,
      ),
      const Vehicle(
        id: 'veh_4',
        userId: 'usr_3',
        modelName: 'Honda Beat Street',
        year: 2022,
        odometerKm: 18400,
        plateNumber: 'AB 6712 GH',
        isPrimary: true,
      ),
    ]);

    _services.addAll([
      const ServiceItem(
        id: 'srv_1',
        name: 'Servis Rutin Injeksi',
        category: 'Servis Rutin',
        price: 75000,
        durationMinutes: 45,
        isPopular: true,
      ),
      const ServiceItem(
        id: 'srv_2',
        name: 'Ganti Oli Mesin MPX2',
        category: 'Ganti Oli',
        price: 60000,
        durationMinutes: 15,
        isPopular: true,
      ),
      const ServiceItem(
        id: 'srv_3',
        name: 'Ganti Oli Mesin SPX2',
        category: 'Ganti Oli',
        price: 55000,
        durationMinutes: 15,
        isPopular: false,
      ),
      const ServiceItem(
        id: 'srv_4',
        name: 'Ganti Kampas Rem Depan',
        category: 'Pengereman',
        price: 85000,
        durationMinutes: 20,
        isPopular: false,
      ),
      const ServiceItem(
        id: 'srv_5',
        name: 'Servis CVT & Pembersihan',
        category: 'CVT & Transmisi',
        price: 75000,
        durationMinutes: 40,
        isPopular: true,
      ),
      const ServiceItem(
        id: 'srv_6',
        name: 'Tune Up Throttle Body',
        category: 'Mesin',
        price: 95000,
        durationMinutes: 50,
        isPopular: false,
      ),
    ]);

    // Chronologically consistent seed bookings
    final b1Created = today.add(const Duration(hours: 9, minutes: 41));
    final b1Start = today.add(const Duration(hours: 10, minutes: 15));
    final b1 = Booking(
      id: 'bk_1',
      bookingCode: '#BKL-2026-089',
      queueNumber: '#A-04',
      userId: 'usr_1',
      customerNameSnapshot: user1.fullName,
      vehicleId: 'veh_1',
      vehicleNameSnapshot: 'Honda Vario 160 ABS',
      plateNumberSnapshot: 'AB 4521 XY',
      mechanicName: 'Mas Budi',
      scheduledDate: today,
      scheduledSlot: '10:30',
      complaintNote: 'Tarikan awal agak gredek saat pagi hari',
      status: BookingStatus.inProgress,
      estFinishTime: b1Start.add(const Duration(minutes: 60)), // 11:15
      createdAt: b1Created,
      items: const [
        BookingItem(
          id: 'bi_1',
          bookingId: 'bk_1',
          serviceId: 'srv_1',
          itemName: 'Servis Rutin Injeksi',
          priceSnapshot: 75000,
          durationSnapshot: 45,
        ),
        BookingItem(
          id: 'bi_2',
          bookingId: 'bk_1',
          serviceId: 'srv_2',
          itemName: 'Ganti Oli Mesin MPX2',
          priceSnapshot: 60000,
          durationSnapshot: 15,
        ),
      ],
      logs: [
        BookingLog(
          id: 'lg_1',
          bookingId: 'bk_1',
          stage: BookingStatus.confirmed,
          note: 'Jadwal servis disetujui',
          timestamp: today.add(const Duration(hours: 9, minutes: 50)),
          updatedBy: 'Admin KlinikOto',
        ),
        BookingLog(
          id: 'lg_2',
          bookingId: 'bk_1',
          stage: BookingStatus.inspecting,
          note: 'Kondisi motor diperiksa mekanik',
          timestamp: today.add(const Duration(hours: 10, minutes: 5)),
          updatedBy: 'Mas Budi',
        ),
        BookingLog(
          id: 'lg_3',
          bookingId: 'bk_1',
          stage: BookingStatus.inProgress,
          note: 'Servis rutin dan ganti oli dikerjakan',
          timestamp: b1Start,
          updatedBy: 'Mas Budi',
        ),
      ],
    );

    final b2 = Booking(
      id: 'bk_2',
      bookingCode: '#BKL-2026-090',
      queueNumber: '#A-05',
      userId: 'usr_2',
      customerNameSnapshot: user2.fullName,
      vehicleId: 'veh_3',
      vehicleNameSnapshot: 'Yamaha NMAX 155',
      plateNumberSnapshot: 'AB 2910 KQ',
      scheduledDate: today,
      scheduledSlot: '10:30',
      complaintNote: 'Rem depan bunyi berdecit saat hujan',
      status: BookingStatus.waiting,
      createdAt: today.add(const Duration(hours: 9, minutes: 55)),
      items: const [
        BookingItem(
          id: 'bi_3',
          bookingId: 'bk_2',
          serviceId: 'srv_4',
          itemName: 'Ganti Kampas Rem Depan',
          priceSnapshot: 85000,
          durationSnapshot: 20,
        ),
      ],
      logs: [
        BookingLog(
          id: 'lg_4',
          bookingId: 'bk_2',
          stage: BookingStatus.waiting,
          note: 'Booking dibuat pelanggan, menunggu konfirmasi admin',
          timestamp: today.add(const Duration(hours: 9, minutes: 55)),
          updatedBy: user2.fullName,
        ),
      ],
    );

    final b3 = Booking(
      id: 'bk_3',
      bookingCode: '#BKL-2026-088',
      queueNumber: '#A-03',
      userId: 'usr_3',
      customerNameSnapshot: user3.fullName,
      vehicleId: 'veh_4',
      vehicleNameSnapshot: 'Honda Beat Street',
      plateNumberSnapshot: 'AB 6712 GH',
      mechanicName: 'Mas Rian',
      scheduledDate: today,
      scheduledSlot: '09:00',
      status: BookingStatus.inspecting,
      estFinishTime: today.add(const Duration(hours: 10, minutes: 45)),
      createdAt: today.add(const Duration(hours: 8, minutes: 40)),
      items: const [
        BookingItem(
          id: 'bi_4',
          bookingId: 'bk_3',
          serviceId: 'srv_5',
          itemName: 'Servis CVT & Pembersihan',
          priceSnapshot: 75000,
          durationSnapshot: 40,
        ),
      ],
      logs: [
        BookingLog(
          id: 'lg_5',
          bookingId: 'bk_3',
          stage: BookingStatus.confirmed,
          note: 'Jadwal servis disetujui',
          timestamp: today.add(const Duration(hours: 8, minutes: 45)),
          updatedBy: 'Admin KlinikOto',
        ),
        BookingLog(
          id: 'lg_6',
          bookingId: 'bk_3',
          stage: BookingStatus.inspecting,
          note: 'Pengecekan awal area CVT',
          timestamp: today.add(const Duration(hours: 9, minutes: 10)),
          updatedBy: 'Mas Rian',
        ),
      ],
    );

    // Completed history for primary demo user (makes total = 4 Transaksi matching PRD/Mockup!)
    final hist1Date = today.subtract(const Duration(days: 33));
    final b4 = Booking(
      id: 'bk_4',
      bookingCode: '#BKL-2026-064',
      queueNumber: '#A-02',
      userId: 'usr_1',
      customerNameSnapshot: user1.fullName,
      vehicleId: 'veh_1',
      vehicleNameSnapshot: 'Honda Vario 160 ABS',
      plateNumberSnapshot: 'AB 4521 XY',
      mechanicName: 'Mas Budi',
      scheduledDate: hist1Date,
      scheduledSlot: '13:00',
      status: BookingStatus.completed,
      finalTotal: 60000,
      finalNote: 'Oli mesin diganti baru, kondisi mesin normal.',
      createdAt: hist1Date.add(const Duration(hours: 12, minutes: 30)),
      items: const [
        BookingItem(
          id: 'bi_5',
          bookingId: 'bk_4',
          serviceId: 'srv_2',
          itemName: 'Ganti Oli Mesin MPX2',
          priceSnapshot: 60000,
          durationSnapshot: 15,
        ),
      ],
      logs: [
        BookingLog(
          id: 'lg_7',
          bookingId: 'bk_4',
          stage: BookingStatus.confirmed,
          note: 'Jadwal servis disetujui',
          timestamp: hist1Date.add(const Duration(hours: 12, minutes: 40)),
          updatedBy: 'Admin KlinikOto',
        ),
        BookingLog(
          id: 'lg_8',
          bookingId: 'bk_4',
          stage: BookingStatus.inspecting,
          note: 'Pengecekan awal selesai',
          timestamp: hist1Date.add(const Duration(hours: 13, minutes: 0)),
          updatedBy: 'Mas Budi',
        ),
        BookingLog(
          id: 'lg_9',
          bookingId: 'bk_4',
          stage: BookingStatus.inProgress,
          note: 'Penggantian oli mesin',
          timestamp: hist1Date.add(const Duration(hours: 13, minutes: 5)),
          updatedBy: 'Mas Budi',
        ),
        BookingLog(
          id: 'lg_10',
          bookingId: 'bk_4',
          stage: BookingStatus.completed,
          note: 'Servis selesai, nota akhir diterbitkan',
          timestamp: hist1Date.add(const Duration(hours: 13, minutes: 20)),
          updatedBy: 'Admin KlinikOto',
        ),
      ],
    );

    final hist2Date = today.subtract(const Duration(days: 76));
    final b5 = Booking(
      id: 'bk_5',
      bookingCode: '#BKL-2026-041',
      queueNumber: '#A-06',
      userId: 'usr_1',
      customerNameSnapshot: user1.fullName,
      vehicleId: 'veh_2',
      vehicleNameSnapshot: 'Yamaha Mio M3',
      plateNumberSnapshot: 'AB 3108 XZ',
      mechanicName: 'Mas Agus',
      scheduledDate: hist2Date,
      scheduledSlot: '10:30',
      status: BookingStatus.completed,
      finalTotal: 160000,
      finalNote: 'CVT dibersihkan & kampas rem depan diganti baru.',
      createdAt: hist2Date.add(const Duration(hours: 10, minutes: 0)),
      items: const [
        BookingItem(
          id: 'bi_6',
          bookingId: 'bk_5',
          serviceId: 'srv_5',
          itemName: 'Servis CVT & Pembersihan',
          priceSnapshot: 75000,
          durationSnapshot: 40,
        ),
        BookingItem(
          id: 'bi_7',
          bookingId: 'bk_5',
          serviceId: 'srv_4',
          itemName: 'Ganti Kampas Rem Depan',
          priceSnapshot: 85000,
          durationSnapshot: 20,
        ),
      ],
      logs: [
        BookingLog(
          id: 'lg_11',
          bookingId: 'bk_5',
          stage: BookingStatus.confirmed,
          note: 'Jadwal servis disetujui',
          timestamp: hist2Date.add(const Duration(hours: 10, minutes: 10)),
          updatedBy: 'Admin KlinikOto',
        ),
        BookingLog(
          id: 'lg_12',
          bookingId: 'bk_5',
          stage: BookingStatus.inspecting,
          note: 'Pengecekan CVT & sistem rem',
          timestamp: hist2Date.add(const Duration(hours: 10, minutes: 30)),
          updatedBy: 'Mas Agus',
        ),
        BookingLog(
          id: 'lg_13',
          bookingId: 'bk_5',
          stage: BookingStatus.inProgress,
          note: 'Pengerjaan CVT & kampas rem',
          timestamp: hist2Date.add(const Duration(hours: 10, minutes: 45)),
          updatedBy: 'Mas Agus',
        ),
        BookingLog(
          id: 'lg_14',
          bookingId: 'bk_5',
          stage: BookingStatus.completed,
          note: 'Unit siap diambil',
          timestamp: hist2Date.add(const Duration(hours: 11, minutes: 45)),
          updatedBy: 'Admin KlinikOto',
        ),
      ],
    );

    final hist3Date = today.subtract(const Duration(days: 93));
    final b6 = Booking(
      id: 'bk_6',
      bookingCode: '#BKL-2026-028',
      queueNumber: '#A-01',
      userId: 'usr_1',
      customerNameSnapshot: user1.fullName,
      vehicleId: 'veh_1',
      vehicleNameSnapshot: 'Honda Vario 160 ABS',
      plateNumberSnapshot: 'AB 4521 XY',
      mechanicName: 'Mas Budi',
      scheduledDate: hist3Date,
      scheduledSlot: '09:00',
      status: BookingStatus.completed,
      finalTotal: 75000,
      finalNote: 'Servis rutin berkala 10.000 km.',
      createdAt: hist3Date.add(const Duration(hours: 8, minutes: 45)),
      items: const [
        BookingItem(
          id: 'bi_8',
          bookingId: 'bk_6',
          serviceId: 'srv_1',
          itemName: 'Servis Rutin Injeksi',
          priceSnapshot: 75000,
          durationSnapshot: 45,
        ),
      ],
      logs: [
        BookingLog(
          id: 'lg_15',
          bookingId: 'bk_6',
          stage: BookingStatus.confirmed,
          note: 'Jadwal servis disetujui',
          timestamp: hist3Date.add(const Duration(hours: 8, minutes: 50)),
          updatedBy: 'Admin KlinikOto',
        ),
        BookingLog(
          id: 'lg_16',
          bookingId: 'bk_6',
          stage: BookingStatus.inspecting,
          note: 'Pengecekan unit selesai',
          timestamp: hist3Date.add(const Duration(hours: 9, minutes: 0)),
          updatedBy: 'Mas Budi',
        ),
        BookingLog(
          id: 'lg_17',
          bookingId: 'bk_6',
          stage: BookingStatus.inProgress,
          note: 'Servis rutin injeksi',
          timestamp: hist3Date.add(const Duration(hours: 9, minutes: 10)),
          updatedBy: 'Mas Budi',
        ),
        BookingLog(
          id: 'lg_18',
          bookingId: 'bk_6',
          stage: BookingStatus.completed,
          note: 'Selesai tepat waktu',
          timestamp: hist3Date.add(const Duration(hours: 9, minutes: 55)),
          updatedBy: 'Admin KlinikOto',
        ),
      ],
    );

    _bookings.addAll([b1, b2, b3, b4, b5, b6]);
  }

  // Getters
  UserAccount? get currentUser => _currentUser;
  WorkshopSettings get settings => _settings;

  List<ServiceItem> get allServices => List.unmodifiable(_services);
  List<ServiceItem> get activeServices =>
      _services.where((s) => s.isActive).toList();

  List<ServiceItem> get popularServices =>
      _services.where((s) => s.isActive && s.isPopular).toList();

  /// Computes lowest price in a category for dynamic "Mulai Rp ..." labels
  int lowestPriceForCategory(String category, int fallbackPrice) {
    final matching = _services
        .where((s) => s.isActive && s.category == category)
        .map((s) => s.price)
        .toList();
    if (matching.isEmpty) return fallbackPrice;
    matching.sort();
    return matching.first;
  }

  List<Vehicle> get currentUserVehicles {
    if (_currentUser == null) return [];
    final list = _vehicles.where((v) => v.userId == _currentUser!.id).toList();
    list.sort((a, b) => (b.isPrimary ? 1 : 0).compareTo(a.isPrimary ? 1 : 0));
    return list;
  }

  Vehicle? get primaryVehicle {
    final list = currentUserVehicles;
    if (list.isEmpty) return null;
    return list.firstWhere((v) => v.isPrimary, orElse: () => list.first);
  }

  List<Booking> get currentUserBookings {
    if (_currentUser == null) return [];
    final list = _bookings.where((b) => b.userId == _currentUser!.id).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Booking? get currentUserActiveBooking {
    final list = currentUserBookings.where((b) => b.status.isActive).toList();
    if (list.isEmpty) return null;
    return list.first;
  }

  Booking? getBookingById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  List<Booking> get allBookingsSorted {
    final list = List<Booking>.from(_bookings);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Booking> get adminWaitingBookings {
    final list = _bookings
        .where((b) => b.status == BookingStatus.waiting)
        .toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  List<Booking> get adminInWorkBookings {
    final list = _bookings.where((b) => b.status.isInWorkQueue).toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  List<Booking> get adminActiveQueueBookings {
    final list = _bookings.where((b) => b.status.isActive).toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  List<Booking> get completedBookings {
    final list = _bookings
        .where((b) => b.status == BookingStatus.completed)
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int get completedGrossRevenue => _bookings
      .where((b) => b.status == BookingStatus.completed)
      .fold<int>(0, (sum, b) => sum + b.displayTotal);

  int netRevenue({int operationalExpense = 0}) {
    final net = completedGrossRevenue - operationalExpense;
    return net < 0 ? 0 : net;
  }

  static String monthKey(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    return '${date.year}-$m';
  }

  int operationalExpenseForMonth(String month) {
    final val = _monthlyOperationalExpenses[month] ?? 0;
    return val < 0 ? 0 : val;
  }

  void setMonthlyOperationalExpense(String month, int amount) {
    if (currentUser?.role != UserRole.owner && !_isAdmin) return;
    final clamped = amount < 0 ? 0 : amount;
    if (clamped == 0) {
      _monthlyOperationalExpenses.remove(month);
    } else {
      _monthlyOperationalExpenses[month] = clamped;
    }
    notifyListeners();
  }

  List<Booking> completedBookingsForMonth(String month) {
    final list = _bookings
        .where(
          (b) =>
              b.status == BookingStatus.completed &&
              monthKey(b.scheduledDate) == month,
        )
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int completedGrossRevenueForMonth(String month) =>
      completedBookingsForMonth(month)
          .fold<int>(0, (sum, b) => sum + b.displayTotal);

  int netRevenueForMonth(String month) {
    final net =
        completedGrossRevenueForMonth(month) - operationalExpenseForMonth(month);
    return net < 0 ? 0 : net;
  }

  List<String> get availableMonths {
    final months = <String>{
      monthKey(DateTime.now()),
      ..._monthlyOperationalExpenses.keys,
      for (final b in _bookings)
        if (b.status == BookingStatus.completed) monthKey(b.scheduledDate),
    };
    final sorted = months.toList()..sort((a, b) => b.compareTo(a));
    return sorted;
  }

  bool get _isAdmin => currentUser?.role == UserRole.admin;

  // Slot availability checks (atomic local check + time check)
  int slotBookedCount(DateTime date, String slot) {
    return _bookings.where((b) {
      final sameDate =
          b.scheduledDate.year == date.year &&
          b.scheduledDate.month == date.month &&
          b.scheduledDate.day == date.day;
      return sameDate &&
          b.scheduledSlot == slot &&
          b.status != BookingStatus.rejected &&
          b.status != BookingStatus.cancelled;
    }).length;
  }

  bool isSlotPast(DateTime date, String slot, [DateTime? now]) {
    final ref = now ?? DateTime.now();
    final isToday =
        date.year == ref.year && date.month == ref.month && date.day == ref.day;
    if (!isToday) return false;
    final parts = slot.split(':');
    if (parts.length != 2) return false;
    final slotHour = int.tryParse(parts[0]) ?? 0;
    final slotMin = int.tryParse(parts[1]) ?? 0;
    final slotDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      slotHour,
      slotMin,
    );
    return !slotDateTime.isAfter(ref);
  }

  bool isSlotAvailable(DateTime date, String slot, [DateTime? now]) {
    if (!_settings.isOpen) return false;
    if (isSlotPast(date, slot, now)) return false;
    return slotBookedCount(date, slot) < _settings.maxCapacityPerSlot;
  }

  // Authentication
  String? login(String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      return 'Format email tidak valid.';
    }
    if (password.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    final hash = hashPassword(password);
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized && user.passwordHash == hash) {
        _currentUser = user;
        notifyListeners();
        return null;
      }
    }
    return 'Email atau kata sandi salah.';
  }

  static bool isValidWhatsapp(String input) {
    final cleaned = input.replaceAll(RegExp(r'[\s\-]'), '');
    return RegExp(r'^(08|\+628|628)\d{7,12}$').hasMatch(cleaned);
  }

  String? registerCustomer({
    required String fullName,
    required String whatsappNumber,
    required String email,
    required String password,
  }) {
    final name = fullName.trim();
    final wa = whatsappNumber.trim();
    final mail = email.trim().toLowerCase();

    if (name.length < 3) {
      return 'Nama lengkap minimal 3 karakter.';
    }
    if (!isValidWhatsapp(wa)) {
      return 'Nomor WhatsApp harus format Indonesia (contoh: 081234567890).';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail)) {
      return 'Format email tidak valid.';
    }
    if (password.length < 8) {
      return 'Kata sandi minimal 8 karakter.';
    }
    if (_users.any((u) => u.email.toLowerCase() == mail)) {
      return 'Email sudah terdaftar.';
    }
    final cleanWa = wa.replaceAll(RegExp(r'[\s\-]'), '');
    if (_users.any(
      (u) => u.whatsappNumber.replaceAll(RegExp(r'[\s\-]'), '') == cleanWa,
    )) {
      return 'Nomor WhatsApp sudah terdaftar.';
    }

    final newUser = UserAccount(
      id: _nextId('usr'),
      role: UserRole.customer,
      fullName: name,
      whatsappNumber: cleanWa,
      email: mail,
      passwordHash: hashPassword(password),
      notifEnabled: true,
      createdAt: DateTime.now(),
    );
    _users.add(newUser);
    _currentUser = newUser;
    notifyListeners();
    return null;
  }

  UserAccount? findUserByEmailOrWhatsapp(String identifier) {
    final q = identifier.trim().toLowerCase().replaceAll(RegExp(r'[\s\-]'), '');
    for (final u in _users) {
      final cleanWa = u.whatsappNumber.replaceAll(RegExp(r'[\s\-]'), '');
      if (u.email.toLowerCase() == q || cleanWa == q) {
        return u;
      }
    }
    return null;
  }

  String? resetPassword({
    required String identifier,
    required String newPassword,
  }) {
    if (newPassword.length < 8) {
      return 'Kata sandi baru minimal 8 karakter.';
    }
    final target = findUserByEmailOrWhatsapp(identifier);
    if (target == null) {
      return 'Akun tidak ditemukan.';
    }
    final idx = _users.indexWhere((u) => u.id == target.id);
    _users[idx] = _users[idx].copyWith(passwordHash: hashPassword(newPassword));
    notifyListeners();
    return null;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Profile
  String? updateProfile({
    required String fullName,
    required String whatsappNumber,
  }) {
    if (_currentUser == null) return 'Sesi tidak valid.';
    final name = fullName.trim();
    final wa = whatsappNumber.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (name.length < 3) return 'Nama lengkap minimal 3 karakter.';
    if (!isValidWhatsapp(wa)) return 'Format nomor WhatsApp tidak valid.';
    final conflict = _users.any(
      (u) =>
          u.id != _currentUser!.id &&
          u.whatsappNumber.replaceAll(RegExp(r'[\s\-]'), '') == wa,
    );
    if (conflict) return 'Nomor WhatsApp sudah digunakan akun lain.';

    final idx = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(fullName: name, whatsappNumber: wa);
      _currentUser = _users[idx];
      notifyListeners();
    }
    return null;
  }

  String? changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    if (_currentUser == null) return 'Sesi tidak valid.';
    if (hashPassword(oldPassword) != _currentUser!.passwordHash) {
      return 'Kata sandi lama tidak sesuai.';
    }
    if (newPassword.length < 8) {
      return 'Kata sandi baru minimal 8 karakter.';
    }
    final idx = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(
        passwordHash: hashPassword(newPassword),
      );
      _currentUser = _users[idx];
      notifyListeners();
    }
    return null;
  }

  void toggleNotifications(bool enabled) {
    if (_currentUser == null) return;
    final idx = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(notifEnabled: enabled);
      _currentUser = _users[idx];
      notifyListeners();
    }
  }

  // Vehicles CRUD
  void addVehicle({
    required String modelName,
    required int year,
    required int odometerKm,
    required String plateNumber,
    bool makePrimary = false,
  }) {
    if (_currentUser == null) return;
    final userVehicles = currentUserVehicles;
    final shouldBePrimary = userVehicles.isEmpty || makePrimary;
    if (shouldBePrimary) {
      for (int i = 0; i < _vehicles.length; i++) {
        if (_vehicles[i].userId == _currentUser!.id) {
          _vehicles[i] = _vehicles[i].copyWith(isPrimary: false);
        }
      }
    }
    _vehicles.add(
      Vehicle(
        id: _nextId('veh'),
        userId: _currentUser!.id,
        modelName: modelName.trim(),
        year: year,
        odometerKm: odometerKm,
        plateNumber: plateNumber.trim().toUpperCase(),
        isPrimary: shouldBePrimary,
      ),
    );
    notifyListeners();
  }

  void updateVehicle({
    required String vehicleId,
    required String modelName,
    required int year,
    required int odometerKm,
    required String plateNumber,
  }) {
    final idx = _vehicles.indexWhere((v) => v.id == vehicleId);
    if (idx == -1) return;
    _vehicles[idx] = _vehicles[idx].copyWith(
      modelName: modelName.trim(),
      year: year,
      odometerKm: odometerKm,
      plateNumber: plateNumber.trim().toUpperCase(),
    );
    notifyListeners();
  }

  void setPrimaryVehicle(String vehicleId) {
    if (_currentUser == null) return;
    for (int i = 0; i < _vehicles.length; i++) {
      if (_vehicles[i].userId == _currentUser!.id) {
        _vehicles[i] = _vehicles[i].copyWith(
          isPrimary: _vehicles[i].id == vehicleId,
        );
      }
    }
    notifyListeners();
  }

  String? deleteVehicle(String vehicleId) {
    if (_currentUser == null) return 'Sesi tidak valid.';
    final hasActiveBooking = _bookings.any(
      (b) => b.vehicleId == vehicleId && b.status.isActive,
    );
    if (hasActiveBooking) {
      return 'Kendaraan sedang memiliki booking aktif.';
    }
    final idx = _vehicles.indexWhere((v) => v.id == vehicleId);
    if (idx == -1) return 'Kendaraan tidak ditemukan.';
    final wasPrimary = _vehicles[idx].isPrimary;
    _vehicles.removeAt(idx);
    if (wasPrimary) {
      final remaining = currentUserVehicles;
      if (remaining.isNotEmpty) {
        setPrimaryVehicle(remaining.first.id);
        return null;
      }
    }
    notifyListeners();
    return null;
  }

  // Booking creation (Customer)
  ({Booking? booking, String? error}) createBooking({
    required Vehicle vehicle,
    required List<ServiceItem> selectedServices,
    required DateTime scheduledDate,
    required String scheduledSlot,
    String? complaintNote,
  }) {
    if (_currentUser == null) {
      return (booking: null, error: 'Silakan masuk terlebih dahulu.');
    }
    if (!_settings.isOpen) {
      return (
        booking: null,
        error: 'Bengkel sedang tutup. Tidak dapat membuat booking baru.',
      );
    }
    if (selectedServices.isEmpty) {
      return (booking: null, error: 'Pilih minimal satu paket layanan.');
    }
    if (!isSlotAvailable(scheduledDate, scheduledSlot)) {
      return (
        booking: null,
        error: 'Slot jam $scheduledSlot sudah penuh atau telah lewat.',
      );
    }

    _bookingSeq++;
    _queueSeq++;
    final now = DateTime.now();
    final bookingId = _nextId('bk');
    final bookingCode =
        '#BKL-${now.year}-${_bookingSeq.toString().padLeft(3, '0')}';
    final queueNumber = '#A-${_queueSeq.toString().padLeft(2, '0')}';

    final items = selectedServices
        .map(
          (s) => BookingItem(
            id: _nextId('bi'),
            bookingId: bookingId,
            serviceId: s.id,
            itemName: s.name,
            priceSnapshot: s.price,
            durationSnapshot: s.durationMinutes,
          ),
        )
        .toList();

    final booking = Booking(
      id: bookingId,
      bookingCode: bookingCode,
      queueNumber: queueNumber,
      userId: _currentUser!.id,
      customerNameSnapshot: _currentUser!.fullName,
      vehicleId: vehicle.id,
      vehicleNameSnapshot: vehicle.modelName,
      plateNumberSnapshot: vehicle.plateNumber,
      scheduledDate: DateTime(
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
      ),
      scheduledSlot: scheduledSlot,
      complaintNote: complaintNote?.trim().isEmpty == true
          ? null
          : complaintNote?.trim(),
      status: BookingStatus.waiting,
      createdAt: now,
      items: items,
      logs: [
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: BookingStatus.waiting,
          note: 'Booking dibuat, menunggu konfirmasi admin bengkel',
          timestamp: now,
          updatedBy: _currentUser!.fullName,
        ),
      ],
    );

    _bookings.add(booking);
    notifyListeners();
    return (booking: booking, error: null);
  }

  String? cancelBookingByCustomer(String bookingId) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return 'Booking tidak ditemukan.';
    final b = _bookings[idx];
    if (b.status != BookingStatus.waiting) {
      return 'Booking hanya bisa dibatalkan saat status masih Menunggu.';
    }
    final logs = List<BookingLog>.from(b.logs)
      ..add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: BookingStatus.cancelled,
          note: 'Dibatalkan oleh pelanggan',
          timestamp: DateTime.now(),
          updatedBy: _currentUser?.fullName ?? 'Pelanggan',
        ),
      );
    _bookings[idx] = b.copyWith(status: BookingStatus.cancelled, logs: logs);
    notifyListeners();
    return null;
  }

  // Customer Approval for Additional Spareparts / Actions (FR-APP-01)
  void respondAdditionalItem({
    required String bookingId,
    required String itemId,
    required bool approve,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = _bookings[idx];
    final updatedItems = b.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(
          approvalStatus: approve
              ? ApprovalStatus.approved
              : ApprovalStatus.rejected,
        );
      }
      return item;
    }).toList();

    final itemName = b.items.firstWhere((e) => e.id == itemId).itemName;
    final updatedLogs = List<BookingLog>.from(b.logs)
      ..add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: b.status,
          note: approve
              ? 'Pelanggan menyetujui tambahan: $itemName'
              : 'Pelanggan menolak tambahan: $itemName',
          timestamp: DateTime.now(),
          updatedBy: _currentUser?.fullName ?? b.customerNameSnapshot,
        ),
      );

    var updatedBooking = b.copyWith(items: updatedItems, logs: updatedLogs);
    if (approve && b.estFinishTime != null) {
      final extraMinutes = b.items
          .firstWhere((e) => e.id == itemId)
          .durationSnapshot;
      updatedBooking = updatedBooking.copyWith(
        estFinishTime: b.estFinishTime!.add(Duration(minutes: extraMinutes)),
      );
    }
    _bookings[idx] = updatedBooking;
    notifyListeners();
  }

  // Admin Actions
  void adminAcceptAndInspect({
    required String bookingId,
    required String mechanicName,
  }) {
    if (!_isAdmin) return;
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = _bookings[idx];
    final now = DateTime.now();
    final updatedLogs = List<BookingLog>.from(b.logs)
      ..add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: BookingStatus.confirmed,
          note: 'Jadwal servis disetujui',
          timestamp: now,
          updatedBy: _currentUser?.fullName ?? 'Admin KlinikOto',
        ),
      )
      ..add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: BookingStatus.inspecting,
          note: 'Unit diterima & dicek oleh $mechanicName',
          timestamp: now.add(const Duration(minutes: 1)),
          updatedBy: mechanicName,
        ),
      );

    _bookings[idx] = b.copyWith(
      status: BookingStatus.inspecting,
      mechanicName: mechanicName,
      estFinishTime: now.add(Duration(minutes: b.approvedDurationMinutes)),
      logs: updatedLogs,
    );
    notifyListeners();
  }

  void adminStartWork(String bookingId) {
    if (!_isAdmin) return;
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = _bookings[idx];
    final now = DateTime.now();
    final updatedLogs = List<BookingLog>.from(b.logs)
      ..add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: BookingStatus.inProgress,
          note: 'Pengerjaan servis dimulai',
          timestamp: now,
          updatedBy: b.mechanicName ?? 'Mekanik',
        ),
      );

    _bookings[idx] = b.copyWith(
      status: BookingStatus.inProgress,
      estFinishTime: now.add(Duration(minutes: b.approvedDurationMinutes)),
      logs: updatedLogs,
    );
    notifyListeners();
  }

  void adminRejectBooking({
    required String bookingId,
    required String reason,
  }) {
    if (!_isAdmin) return;
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = _bookings[idx];
    final updatedLogs = List<BookingLog>.from(b.logs)
      ..add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: BookingStatus.rejected,
          note: 'Ditolak admin: ${reason.trim()}',
          timestamp: DateTime.now(),
          updatedBy: _currentUser?.fullName ?? 'Admin KlinikOto',
        ),
      );

    _bookings[idx] = b.copyWith(
      status: BookingStatus.rejected,
      rejectionReason: reason.trim(),
      logs: updatedLogs,
    );
    notifyListeners();
  }

  void adminRequestAdditionalItem({
    required String bookingId,
    required String itemName,
    required int price,
    required int durationMinutes,
    required String reasonNote,
  }) {
    if (!_isAdmin) return;
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = _bookings[idx];
    final newItem = BookingItem(
      id: _nextId('bi'),
      bookingId: bookingId,
      itemName: itemName.trim(),
      priceSnapshot: price,
      durationSnapshot: durationMinutes,
      isAdditional: true,
      approvalStatus: ApprovalStatus.pending,
      reasonNote: reasonNote.trim(),
    );
    final updatedItems = List<BookingItem>.from(b.items)..add(newItem);
    final updatedLogs = List<BookingLog>.from(b.logs)
      ..add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: b.status,
          note: 'Mengajukan persetujuan tambahan: ${itemName.trim()}',
          timestamp: DateTime.now(),
          updatedBy: b.mechanicName ?? 'Admin KlinikOto',
        ),
      );

    _bookings[idx] = b.copyWith(items: updatedItems, logs: updatedLogs);
    notifyListeners();
  }

  void adminCompleteBooking({
    required String bookingId,
    required int finalTotal,
    String? finalNote,
  }) {
    if (!_isAdmin) return;
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final b = _bookings[idx];
    final now = DateTime.now();
    final updatedLogs = List<BookingLog>.from(b.logs);

    // Ensure sequential stages exist if completed directly from inspecting
    if (b.status == BookingStatus.inspecting) {
      updatedLogs.add(
        BookingLog(
          id: _nextId('lg'),
          bookingId: bookingId,
          stage: BookingStatus.inProgress,
          note: 'Pengerjaan servis diselesaikan',
          timestamp: now,
          updatedBy: b.mechanicName ?? 'Mekanik',
        ),
      );
    }

    updatedLogs.add(
      BookingLog(
        id: _nextId('lg'),
        bookingId: bookingId,
        stage: BookingStatus.completed,
        note: finalNote?.trim().isNotEmpty == true
            ? finalNote!.trim()
            : 'Servis selesai & nota akhir diterbitkan',
        timestamp: now.add(const Duration(minutes: 1)),
        updatedBy: _currentUser?.fullName ?? 'Admin KlinikOto',
      ),
    );

    _bookings[idx] = b.copyWith(
      status: BookingStatus.completed,
      finalTotal: finalTotal,
      finalNote: finalNote?.trim().isEmpty == true ? null : finalNote?.trim(),
      logs: updatedLogs,
    );
    notifyListeners();
  }

  // Admin Catalog CRUD
  void saveService({
    String? serviceId,
    required String name,
    required String category,
    required int price,
    required int durationMinutes,
    required bool isPopular,
    required bool isActive,
  }) {
    if (!_isAdmin) return;
    if (serviceId == null) {
      _services.add(
        ServiceItem(
          id: _nextId('srv'),
          name: name.trim(),
          category: category.trim(),
          price: price,
          durationMinutes: durationMinutes,
          isPopular: isPopular,
          isActive: isActive,
        ),
      );
    } else {
      final idx = _services.indexWhere((s) => s.id == serviceId);
      if (idx != -1) {
        _services[idx] = _services[idx].copyWith(
          name: name.trim(),
          category: category.trim(),
          price: price,
          durationMinutes: durationMinutes,
          isPopular: isPopular,
          isActive: isActive,
        );
      }
    }
    notifyListeners();
  }

  void deleteService(String serviceId) {
    if (!_isAdmin) return;
    _services.removeWhere((s) => s.id == serviceId);
    notifyListeners();
  }

  // Admin Workshop Settings
  void toggleWorkshopOpen() {
    if (!_isAdmin) return;
    _settings = _settings.copyWith(isOpen: !_settings.isOpen);
    notifyListeners();
  }

  void updateWorkshopSettings({
    bool? isOpen,
    int? maxCapacityPerSlot,
    String? adminContactWhatsapp,
    String? openHoursText,
    List<String>? mechanics,
  }) {
    if (!_isAdmin) return;
    _settings = _settings.copyWith(
      isOpen: isOpen,
      maxCapacityPerSlot: maxCapacityPerSlot,
      adminContactWhatsapp: adminContactWhatsapp,
      openHoursText: openHoursText,
      mechanics: mechanics,
    );
    notifyListeners();
  }
}
