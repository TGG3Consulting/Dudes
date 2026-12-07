import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/domain/auth_provider.dart';

class LocationModel {
  final String id;
  final String name;
  final String address;
  final String city;
  final String? phone;
  final Map<String, dynamic>? workingHours;
  final String? photoUrl;
  final int? altegioBranchId;
  final bool isActive;
  final int? altegioStorageId;

  const LocationModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    this.phone,
    this.workingHours,
    this.photoUrl,
    this.altegioBranchId,
    this.isActive = true,
    this.altegioStorageId,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
        id: json['id'] as String,
        name: json['name'] as String,
        address: json['address'] as String,
        city: json['city'] as String? ?? 'Yerevan',
        phone: json['phone'] as String?,
        workingHours: json['working_hours'] as Map<String, dynamic>?,
        photoUrl: json['photo_url'] as String?,
        altegioBranchId: json['altegio_branch_id'] as int?,
        isActive: json['is_active'] as bool? ?? true,
        altegioStorageId: (json['altegio_storage_id'] as num?)?.toInt(),
      );
}

final locationsProvider = FutureProvider<List<LocationModel>>((ref) async {
  final response = await Supabase.instance.client
      .from('locations')
      .select()
      .eq('is_active', true)
      .order('sort_order');
  return (response as List)
      .map((e) => LocationModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

final selectedLocationProvider = StateProvider<LocationModel?>((ref) {
  ref.watch(currentUserProvider.select((user) => user?.id));
  return null;
});

final activeSelectedLocationProvider = Provider<LocationModel?>((ref) {
  final selected = ref.watch(selectedLocationProvider);
  if (selected == null) return null;
  final locations = ref.watch(locationsProvider).valueOrNull;
  return locations?.where((location) => location.id == selected.id).firstOrNull;
});

final adminLocationsProvider = FutureProvider.autoDispose<List<LocationModel>>((
  ref,
) async {
  final rows = await Supabase.instance.client
      .from('locations')
      .select()
      .order('sort_order');
  return rows.map(LocationModel.fromJson).toList();
});

final adminLocationProvider =
    FutureProvider.autoDispose.family<LocationModel?, String>((ref, id) async {
  final row = await Supabase.instance.client
      .from('locations')
      .select()
      .eq('id', id)
      .maybeSingle();
  return row == null ? null : LocationModel.fromJson(row);
});
