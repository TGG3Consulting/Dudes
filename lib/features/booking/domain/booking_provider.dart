import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/domain/auth_provider.dart';
import 'booking_models.dart';

bool bookingProviderAccessDenied(Object? details) =>
    details is Map && details['error'] == 'booking_provider_access_denied';

// ─── App Settings ─────────────────────────────────────────────────────────────

final appSettingsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  try {
    final data = await Supabase.instance.client
        .from('app_settings')
        .select()
        .maybeSingle();
    return data as Map<String, dynamic>? ?? {'cancel_before_minutes': 120};
  } catch (_) {
    return {'cancel_before_minutes': 120};
  }
});

final cancelBeforeMinutesProvider = Provider<int>((ref) {
  return ref.watch(appSettingsProvider).maybeWhen(
    data: (d) => (d['cancel_before_minutes'] as int?) ?? 120,
    orElse: () => 120,
  );
});

final bookingDraftProvider = StateProvider<BookingDraft>((ref) {
  ref.watch(currentUserProvider.select((user) => user?.id));
  return BookingDraft();
});

final bookingProgressProvider =
    StateProvider<({String locationId, int step})?>((ref) {
  ref.watch(currentUserProvider.select((user) => user?.id));
  return null;
});

final altegioServicesProvider =
    FutureProvider.family<List<ServiceCategoryModel>, String>((ref, companyId) async {
  final response = await Supabase.instance.client.functions
      .invoke('altegio-services', queryParameters: {'company_id': companyId});

  if (response.status != 200) {
    throw Exception('Failed to load services: ${response.status}');
  }

  final payload = response.data as Map<String, dynamic>;
  final json = payload['data'] is Map<String, dynamic>
      ? payload['data'] as Map<String, dynamic>
      : payload;

  final rawCategories = json['category'] as List<dynamic>?
      ?? json['categories'] as List<dynamic>?
      ?? [];
  final rawServices = json['services'] as List<dynamic>?
      ?? (json['data'] is List ? json['data'] as List<dynamic> : null)
      ?? [];

  if (rawServices.isEmpty) return [];

  final categoryNames = <int, String>{
    for (final c in rawCategories)
      (c as Map<String, dynamic>)['id'] as int:
          c['title'] as String? ?? '',
  };

  final byCategory = <int, List<ServiceModel>>{};
  for (final raw in rawServices) {
    final map = raw as Map<String, dynamic>;
    final catId = map['category_id'] as int? ?? 0;
    final service = ServiceModel.fromJson(map);
    if (service.name.isNotEmpty) {
      byCategory.putIfAbsent(catId, () => []).add(service);
    }
  }

  return byCategory.entries
      .map((e) => ServiceCategoryModel(
            id: e.key,
            name: categoryNames[e.key] ?? '',
            services: e.value,
          ))
      .toList();
});

class StaffParams {
  final String companyId;
  final int serviceId;

  const StaffParams({required this.companyId, required this.serviceId});

  @override
  bool operator ==(Object other) =>
      other is StaffParams &&
      other.companyId == companyId &&
      other.serviceId == serviceId;

  @override
  int get hashCode => Object.hash(companyId, serviceId);
}

final altegioStaffProvider =
    FutureProvider.family<List<StaffModel>, StaffParams>((ref, params) async {
  final response = await Supabase.instance.client.functions.invoke(
    'altegio-staff',
    queryParameters: {
      'company_id': params.companyId,
      'service_ids[]': params.serviceId.toString(),
    },
  );

  if (response.status != 200) {
    throw Exception('Failed to load barbers: ${response.status}');
  }

  // Altegio returns a plain array: [{id, name, specialization, avatar, ...}]
  final raw = response.data;
  final list = raw is List ? raw : (raw as Map<String, dynamic>)['data'] as List? ?? [];
  return (list as List<dynamic>)
      .map((e) => StaffModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

class SlotsParams {
  final String companyId;
  final int staffId;
  final String date;
  final int serviceId;

  const SlotsParams({
    required this.companyId,
    required this.staffId,
    required this.date,
    required this.serviceId,
  });

  @override
  bool operator ==(Object other) =>
      other is SlotsParams &&
      other.companyId == companyId &&
      other.staffId == staffId &&
      other.date == date &&
      other.serviceId == serviceId;

  @override
  int get hashCode => Object.hash(companyId, staffId, date, serviceId);
}

final altegioSlotsProvider =
    FutureProvider.family<List<TimeSlotModel>, SlotsParams>((ref, params) async {
  final response = await Supabase.instance.client.functions.invoke(
    'altegio-slots',
    queryParameters: {
      'company_id': params.companyId,
      'staff_id': params.staffId.toString(),
      'date': params.date,
      'service_ids[]': params.serviceId.toString(),
    },
  );

  if (response.status != 200) {
    throw Exception('Failed to load slots: ${response.status}');
  }

  // Altegio returns a plain array: [{time, seance_length, sum_length, datetime}]
  final raw = response.data;
  final list = raw is List ? raw : (raw as Map<String, dynamic>)['data'] as List? ?? [];
  return (list as List<dynamic>).map((e) {
    final map = e as Map<String, dynamic>;
    return TimeSlotModel(
      time: map['time'] as String? ?? '',
      datetime: map['datetime'] as String? ?? '',
      durationSeconds: (map['seance_length'] as num?)?.toInt() ?? 3600,
    );
  }).where((s) => s.time.isNotEmpty).toList();
});
