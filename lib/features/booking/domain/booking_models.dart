class ServiceCategoryModel {
  final int id;
  final String name;
  final List<ServiceModel> services;

  const ServiceCategoryModel({
    required this.id,
    required this.name,
    required this.services,
  });

  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    final raw = json['services'] as List<dynamic>? ?? [];
    return ServiceCategoryModel(
      id: json['id'] as int,
      name: json['title'] as String? ?? json['name'] as String? ?? '',
      services: raw
          .map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ServiceModel {
  final int altegioId;
  final String name;
  final int durationMinutes;
  final double price;
  final String? imageUrl;

  const ServiceModel({
    required this.altegioId,
    required this.name,
    required this.durationMinutes,
    required this.price,
    this.imageUrl,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      altegioId: json['id'] as int,
      name: json['title'] as String? ?? json['name'] as String? ?? '',
      durationMinutes: (json['seance_length'] as num?)?.toInt() ??
          (json['duration'] as num?)?.toInt() ??
          30,
      price: (json['price_min'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble() ??
          0.0,
      imageUrl: json['image'] as String?,
    );
  }
}

class StaffModel {
  final int altegioId;
  final String name;
  final String? specialization;
  final String? avatarUrl;

  const StaffModel({
    required this.altegioId,
    required this.name,
    this.specialization,
    this.avatarUrl,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty)
      return parts[0][0].toUpperCase();
    return '?';
  }

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      altegioId: json['id'] as int,
      name: json['name'] as String? ?? '',
      specialization: json['specialization'] as String?,
      avatarUrl: json['avatar'] as String?,
    );
  }
}

class TimeSlotModel {
  final String time;
  final String datetime;
  final int durationSeconds;

  const TimeSlotModel({
    required this.time,
    required this.datetime,
    this.durationSeconds = 3600,
  });

  int get durationMinutes => durationSeconds ~/ 60;
}

class BookingDraft {
  String serviceFilter = '';
  DateTime? browsingDate;
  String comment = '';
  bool isSubmitting = false;
  ServiceModel? selectedService;
  StaffModel? selectedStaff;
  DateTime? selectedDate;
  String? selectedTime;
  String? selectedDatetime;

  void clearSlot() {
    selectedDate = null;
    selectedTime = null;
    selectedDatetime = null;
  }
}
