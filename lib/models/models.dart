import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum UserRole { customer, admin, owner }

enum BookingStatus {
  waiting,
  confirmed,
  inspecting,
  inProgress,
  completed,
  rejected,
  cancelled,
}

extension BookingStatusX on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.waiting:
        return 'Menunggu';
      case BookingStatus.confirmed:
        return 'Booking Dikonfirmasi';
      case BookingStatus.inspecting:
        return 'Pengecekan Awal';
      case BookingStatus.inProgress:
        return 'Sedang Dikerjakan';
      case BookingStatus.completed:
        return 'Selesai';
      case BookingStatus.rejected:
        return 'Ditolak';
      case BookingStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  bool get isActive {
    return this == BookingStatus.waiting ||
        this == BookingStatus.confirmed ||
        this == BookingStatus.inspecting ||
        this == BookingStatus.inProgress;
  }

  bool get isInWorkQueue {
    return this == BookingStatus.confirmed ||
        this == BookingStatus.inspecting ||
        this == BookingStatus.inProgress;
  }

  Color get badgeBg {
    switch (this) {
      case BookingStatus.waiting:
        return AppColors.orangeBg;
      case BookingStatus.confirmed:
      case BookingStatus.inspecting:
        return AppColors.blueBg;
      case BookingStatus.inProgress:
        return AppColors.amberBg;
      case BookingStatus.completed:
        return AppColors.greenBg;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return AppColors.redBg;
    }
  }

  Color get badgeText {
    switch (this) {
      case BookingStatus.waiting:
        return AppColors.orangeText;
      case BookingStatus.confirmed:
      case BookingStatus.inspecting:
        return AppColors.blueText;
      case BookingStatus.inProgress:
        return AppColors.amberText;
      case BookingStatus.completed:
        return AppColors.greenText;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return AppColors.redText;
    }
  }
}

enum ApprovalStatus { approved, pending, rejected }

class UserAccount {
  final String id;
  final UserRole role;
  final String fullName;
  final String whatsappNumber;
  final String email;
  final String passwordHash;
  final bool notifEnabled;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.role,
    required this.fullName,
    required this.whatsappNumber,
    required this.email,
    required this.passwordHash,
    this.notifEnabled = true,
    required this.createdAt,
  });

  String get initials => Formatters.initials(fullName);

  UserAccount copyWith({
    String? fullName,
    String? whatsappNumber,
    String? email,
    String? passwordHash,
    bool? notifEnabled,
  }) {
    return UserAccount(
      id: id,
      role: role,
      fullName: fullName ?? this.fullName,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      notifEnabled: notifEnabled ?? this.notifEnabled,
      createdAt: createdAt,
    );
  }
}

class Vehicle {
  final String id;
  final String userId;
  final String modelName;
  final int year;
  final int odometerKm;
  final String plateNumber;
  final bool isPrimary;

  const Vehicle({
    required this.id,
    required this.userId,
    required this.modelName,
    required this.year,
    required this.odometerKm,
    required this.plateNumber,
    required this.isPrimary,
  });

  Vehicle copyWith({
    String? modelName,
    int? year,
    int? odometerKm,
    String? plateNumber,
    bool? isPrimary,
  }) {
    return Vehicle(
      id: id,
      userId: userId,
      modelName: modelName ?? this.modelName,
      year: year ?? this.year,
      odometerKm: odometerKm ?? this.odometerKm,
      plateNumber: plateNumber ?? this.plateNumber,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

class ServiceItem {
  final String id;
  final String name;
  final String category;
  final int price;
  final int durationMinutes;
  final bool isPopular;
  final bool isActive;

  const ServiceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.durationMinutes,
    this.isPopular = false,
    this.isActive = true,
  });

  ServiceItem copyWith({
    String? name,
    String? category,
    int? price,
    int? durationMinutes,
    bool? isPopular,
    bool? isActive,
  }) {
    return ServiceItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isPopular: isPopular ?? this.isPopular,
      isActive: isActive ?? this.isActive,
    );
  }
}

class BookingItem {
  final String id;
  final String bookingId;
  final String? serviceId;
  final String itemName;
  final int priceSnapshot;
  final int durationSnapshot;
  final bool isAdditional;
  final ApprovalStatus approvalStatus;
  final String? reasonNote;

  const BookingItem({
    required this.id,
    required this.bookingId,
    this.serviceId,
    required this.itemName,
    required this.priceSnapshot,
    required this.durationSnapshot,
    this.isAdditional = false,
    this.approvalStatus = ApprovalStatus.approved,
    this.reasonNote,
  });

  BookingItem copyWith({
    ApprovalStatus? approvalStatus,
    int? priceSnapshot,
    String? itemName,
    String? reasonNote,
  }) {
    return BookingItem(
      id: id,
      bookingId: bookingId,
      serviceId: serviceId,
      itemName: itemName ?? this.itemName,
      priceSnapshot: priceSnapshot ?? this.priceSnapshot,
      durationSnapshot: durationSnapshot,
      isAdditional: isAdditional,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      reasonNote: reasonNote ?? this.reasonNote,
    );
  }
}

class BookingLog {
  final String id;
  final String bookingId;
  final BookingStatus stage;
  final String note;
  final DateTime timestamp;
  final String updatedBy;

  const BookingLog({
    required this.id,
    required this.bookingId,
    required this.stage,
    required this.note,
    required this.timestamp,
    required this.updatedBy,
  });
}

class Booking {
  final String id;
  final String bookingCode;
  final String queueNumber;
  final String userId;
  final String customerNameSnapshot;
  final String vehicleId;
  final String vehicleNameSnapshot;
  final String plateNumberSnapshot;
  final String? mechanicName;
  final DateTime scheduledDate;
  final String scheduledSlot;
  final String? complaintNote;
  final BookingStatus status;
  final String? rejectionReason;
  final DateTime? estFinishTime;
  final int? finalTotal;
  final String? finalNote;
  final DateTime createdAt;
  final List<BookingItem> items;
  final List<BookingLog> logs;

  const Booking({
    required this.id,
    required this.bookingCode,
    required this.queueNumber,
    required this.userId,
    required this.customerNameSnapshot,
    required this.vehicleId,
    required this.vehicleNameSnapshot,
    required this.plateNumberSnapshot,
    this.mechanicName,
    required this.scheduledDate,
    required this.scheduledSlot,
    this.complaintNote,
    required this.status,
    this.rejectionReason,
    this.estFinishTime,
    this.finalTotal,
    this.finalNote,
    required this.createdAt,
    required this.items,
    required this.logs,
  });

  List<BookingItem> get approvedItems =>
      items.where((i) => i.approvalStatus == ApprovalStatus.approved).toList();

  List<BookingItem> get pendingAdditionalItems => items
      .where(
        (i) => i.isAdditional && i.approvalStatus == ApprovalStatus.pending,
      )
      .toList();

  int get estimatedTotal =>
      approvedItems.fold(0, (sum, item) => sum + item.priceSnapshot);

  int get displayTotal => finalTotal ?? estimatedTotal;

  int get approvedDurationMinutes =>
      approvedItems.fold(0, (sum, item) => sum + item.durationSnapshot);

  String get serviceSummary {
    final activeItems = approvedItems;
    if (activeItems.isEmpty) return 'Layanan Bengkel';
    return activeItems.map((e) => e.itemName).join(' + ');
  }

  Booking copyWith({
    String? mechanicName,
    BookingStatus? status,
    String? rejectionReason,
    DateTime? estFinishTime,
    int? finalTotal,
    String? finalNote,
    List<BookingItem>? items,
    List<BookingLog>? logs,
  }) {
    return Booking(
      id: id,
      bookingCode: bookingCode,
      queueNumber: queueNumber,
      userId: userId,
      customerNameSnapshot: customerNameSnapshot,
      vehicleId: vehicleId,
      vehicleNameSnapshot: vehicleNameSnapshot,
      plateNumberSnapshot: plateNumberSnapshot,
      mechanicName: mechanicName ?? this.mechanicName,
      scheduledDate: scheduledDate,
      scheduledSlot: scheduledSlot,
      complaintNote: complaintNote,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      estFinishTime: estFinishTime ?? this.estFinishTime,
      finalTotal: finalTotal ?? this.finalTotal,
      finalNote: finalNote ?? this.finalNote,
      createdAt: createdAt,
      items: items ?? this.items,
      logs: logs ?? this.logs,
    );
  }
}

class WorkshopSettings {
  final bool isOpen;
  final List<String> dailySlots;
  final int maxCapacityPerSlot;
  final String adminContactWhatsapp;
  final String openHoursText;
  final List<String> mechanics;

  const WorkshopSettings({
    required this.isOpen,
    required this.dailySlots,
    required this.maxCapacityPerSlot,
    required this.adminContactWhatsapp,
    required this.openHoursText,
    required this.mechanics,
  });

  WorkshopSettings copyWith({
    bool? isOpen,
    List<String>? dailySlots,
    int? maxCapacityPerSlot,
    String? adminContactWhatsapp,
    String? openHoursText,
    List<String>? mechanics,
  }) {
    return WorkshopSettings(
      isOpen: isOpen ?? this.isOpen,
      dailySlots: dailySlots ?? this.dailySlots,
      maxCapacityPerSlot: maxCapacityPerSlot ?? this.maxCapacityPerSlot,
      adminContactWhatsapp: adminContactWhatsapp ?? this.adminContactWhatsapp,
      openHoursText: openHoursText ?? this.openHoursText,
      mechanics: mechanics ?? this.mechanics,
    );
  }
}
