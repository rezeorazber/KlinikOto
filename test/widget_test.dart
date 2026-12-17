import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klinik_oto/main.dart';
import 'package:klinik_oto/models/models.dart';
import 'package:klinik_oto/state/app_state.dart';

Future<void> _loginViaForm(
  WidgetTester tester,
  String email,
  String password,
) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  final loginBtn = find.text('Masuk Sekarang');
  await tester.ensureVisible(loginBtn);
  await tester.pumpAndSettle();
  await tester.tap(loginBtn);
  await tester.pumpAndSettle();
}

void main() {
  group('KlinikOtoState business logic', () {
    test('Customer registration validates email, WA, and password', () {
      final state = KlinikOtoState();

      expect(
        state.registerCustomer(
          fullName: 'Budi',
          whatsappNumber: '12345',
          email: 'budi@gmail.com',
          password: 'password',
        ),
        isNotNull,
      );

      expect(
        state.registerCustomer(
          fullName: 'Budi Santoso',
          whatsappNumber: '081299998888',
          email: 'budi@gmail.com',
          password: 'short',
        ),
        isNotNull,
      );

      final err = state.registerCustomer(
        fullName: 'Budi Santoso',
        whatsappNumber: '081299998888',
        email: 'budi@gmail.com',
        password: 'password',
      );
      expect(err, isNull);
      expect(state.currentUser?.initials, 'BS');
      expect(state.currentUserVehicles, isEmpty);
    });

    test('End-to-end booking, sparepart approval, and final invoice flow', () {
      final state = KlinikOtoState();
      expect(state.login('user@gmail.com', 'password'), isNull);

      final vehicle = state.primaryVehicle!;
      final services = state.activeServices.take(2).toList();
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      final created = state.createBooking(
        vehicle: vehicle,
        selectedServices: services,
        scheduledDate: tomorrow,
        scheduledSlot: '09:00',
        complaintNote: 'Mesin agak bergetar',
      );
      expect(created.error, isNull);
      final booking = created.booking!;
      expect(booking.status, BookingStatus.waiting);
      expect(booking.bookingCode.startsWith('#BKL-'), isTrue);
      expect(booking.queueNumber.startsWith('#A-'), isTrue);

      final initialTotal = booking.estimatedTotal;

      // Admin accepts and requests additional sparepart
      state.logout();
      expect(state.login('admin@gmail.com', 'password'), isNull);
      state.adminAcceptAndInspect(
        bookingId: booking.id,
        mechanicName: 'Mas Budi',
      );
      expect(
        state.getBookingById(booking.id)!.status,
        BookingStatus.inspecting,
      );

      state.adminStartWork(booking.id);
      expect(
        state.getBookingById(booking.id)!.status,
        BookingStatus.inProgress,
      );

      state.adminRequestAdditionalItem(
        bookingId: booking.id,
        itemName: 'Ganti Busi Iridium',
        price: 50000,
        durationMinutes: 15,
        reasonNote: 'Elektroda busi sudah aus',
      );
      expect(
        state.getBookingById(booking.id)!.pendingAdditionalItems.length,
        1,
      );

      // Customer approves additional item
      state.logout();
      state.login('user@gmail.com', 'password');
      final pendingItem = state
          .getBookingById(booking.id)!
          .pendingAdditionalItems
          .first;
      state.respondAdditionalItem(
        bookingId: booking.id,
        itemId: pendingItem.id,
        approve: true,
      );
      expect(
        state.getBookingById(booking.id)!.estimatedTotal,
        initialTotal + 50000,
      );

      // Admin completes with final invoice
      state.logout();
      state.login('admin@gmail.com', 'password');
      state.adminCompleteBooking(
        bookingId: booking.id,
        finalTotal: initialTotal + 50000,
        finalNote: 'Servis dan penggantian busi selesai.',
      );
      final done = state.getBookingById(booking.id)!;
      expect(done.status, BookingStatus.completed);
      expect(done.displayTotal, initialTotal + 50000);
    });

    test('Slot capacity enforcement blocks overbooking', () {
      final state = KlinikOtoState();
      state.login('user@gmail.com', 'password');
      final vehicle = state.primaryVehicle!;
      final srv = [state.activeServices.first];
      final targetDate = DateTime.now().add(const Duration(days: 2));

      final r1 = state.createBooking(
        vehicle: vehicle,
        selectedServices: srv,
        scheduledDate: targetDate,
        scheduledSlot: '13:00',
      );
      final r2 = state.createBooking(
        vehicle: vehicle,
        selectedServices: srv,
        scheduledDate: targetDate,
        scheduledSlot: '13:00',
      );
      final r3 = state.createBooking(
        vehicle: vehicle,
        selectedServices: srv,
        scheduledDate: targetDate,
        scheduledSlot: '13:00',
      );
      expect(r1.error, isNull);
      expect(r2.error, isNull);
      expect(r3.error, isNotNull);
    });
  });

  group('KlinikOto UI widget tests', () {
    testWidgets('Customer login renders Home, Booking, History, Profile without quick access', (
      tester,
    ) async {
      await tester.pumpWidget(const KlinikOtoApp());
      expect(find.text('Masuk ke Akun'), findsOneWidget);
      expect(find.text('Akses Demo Cepat'), findsNothing);

      await _loginViaForm(tester, 'user@gmail.com', 'password');

      expect(find.text('User'), findsOneWidget);
      expect(find.text('Honda Vario 160 ABS'), findsOneWidget);
      expect(find.text('Sedang Dikerjakan'), findsOneWidget);

      // Navigate to Tracking screen via Pantau
      final pantauBtn = find.text('Pantau');
      await tester.ensureVisible(pantauBtn);
      await tester.pumpAndSettle();
      await tester.tap(pantauBtn);
      await tester.pumpAndSettle();
      expect(find.text('Tracking Servis'), findsOneWidget);
      expect(find.text('#BKL-2026-089'), findsOneWidget);
      expect(find.text('Hubungi Admin Bengkel'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Navigate to Riwayat tab
      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Servis'), findsOneWidget);
      expect(find.text('4 Transaksi'), findsOneWidget);

      // Navigate to Profil tab
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Kelola Garasi'), findsOneWidget);
      expect(find.text('2 Unit'), findsOneWidget);
    });

    testWidgets('Admin login renders Queue, Catalog, Reports, Account', (
      tester,
    ) async {
      await tester.pumpWidget(const KlinikOtoApp());
      await _loginViaForm(tester, 'admin@gmail.com', 'password');

      expect(find.text('Antrean Hari Ini'), findsOneWidget);
      expect(find.text('Admin Mode'), findsOneWidget);
      expect(find.text('Buka'), findsOneWidget);

      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      expect(find.text('Paket & Harga Servis'), findsOneWidget);

      await tester.tap(find.text('Laporan'));
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan Pendapatan'), findsOneWidget);

      await tester.tap(find.text('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Akun & Operasional'), findsOneWidget);
      expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
    });

    testWidgets('Customer can create booking and approve sparepart via UI', (
      tester,
    ) async {
      final state = KlinikOtoState();
      await tester.pumpWidget(KlinikOtoApp(initialState: state));

      await _loginViaForm(tester, 'user@gmail.com', 'password');

      // Open Booking tab
      await tester.tap(find.text('Booking'));
      await tester.pumpAndSettle();
      expect(find.text('Booking Servis'), findsOneWidget);

      // Select service and slot
      await tester.tap(find.text('Servis Rutin Injeksi'));
      await tester.pumpAndSettle();
      expect(find.text('Estimasi Total (1 Layanan)'), findsOneWidget);

      final slotChip = find.text('09:00');
      await tester.ensureVisible(slotChip);
      await tester.pumpAndSettle();
      await tester.tap(slotChip);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Konfirmasi Booking'));
      await tester.pumpAndSettle();
      expect(find.text('Booking Terkirim!'), findsOneWidget);

      await tester.tap(find.text('Pantau Servis'));
      await tester.pumpAndSettle();
      expect(find.text('Tracking Servis'), findsOneWidget);

      // Simulate Admin requesting an additional sparepart on the newly created booking
      final newestBooking = state.currentUserBookings.first;
      state.adminAcceptAndInspect(
        bookingId: newestBooking.id,
        mechanicName: 'Mas Budi',
      );
      state.adminRequestAdditionalItem(
        bookingId: newestBooking.id,
        itemName: 'Kampas Ganda',
        price: 120000,
        durationMinutes: 20,
        reasonNote: 'Kampas ganda sudah tipis',
      );
      await tester.pumpAndSettle();

      expect(find.text('Butuh Persetujuan Tambahan'), findsOneWidget);
      expect(find.text('Kampas Ganda'), findsOneWidget);

      final approveBtn = find.text('Setujui');
      await tester.ensureVisible(approveBtn);
      await tester.pumpAndSettle();
      await tester.tap(approveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Butuh Persetujuan Tambahan'), findsNothing);
      expect(find.text('Tambahan'), findsOneWidget);
    });
  });
}
