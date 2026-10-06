import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'reminder_models.dart';

// ── List provider ─────────────────────────────────────────────────────────────

final reminderConfigsProvider =
    FutureProvider.autoDispose<List<ReminderConfig>>((ref) async {
  final data = await Supabase.instance.client
      .from('reminder_configs')
      .select()
      .order('created_at');
  return (data as List)
      .map((e) => ReminderConfig.fromJson(e as Map<String, dynamic>))
      .toList();
});

// ── Single-item provider (for edit form) ─────────────────────────────────────

final reminderConfigProvider =
    FutureProvider.autoDispose.family<ReminderConfig?, String>((ref, id) async {
  final data = await Supabase.instance.client
      .from('reminder_configs')
      .select()
      .eq('id', id)
      .maybeSingle();
  if (data == null) return null;
  return ReminderConfig.fromJson(data);
});

// ── Mutation helpers (called from UI) ────────────────────────────────────────

/// INSERT or UPDATE a reminder config.
/// Returns the saved record.
Future<ReminderConfig> saveReminderConfig(ReminderConfig config) async {
  final client = Supabase.instance.client;
  if (config.id == null) {
    // INSERT
    final data = await client
        .from('reminder_configs')
        .insert(config.toJson())
        .select()
        .single();
    return ReminderConfig.fromJson(data);
  } else {
    // UPDATE
    final data = await client
        .from('reminder_configs')
        .update(config.toJson())
        .eq('id', config.id!)
        .select()
        .single();
    return ReminderConfig.fromJson(data);
  }
}

/// DELETE a reminder config by id.
Future<void> deleteReminderConfig(String id) async {
  await Supabase.instance.client
      .from('reminder_configs')
      .delete()
      .eq('id', id);
}

/// Toggle the is_active flag without loading the full record.
Future<void> toggleReminderActive(String id, {required bool isActive}) async {
  await Supabase.instance.client
      .from('reminder_configs')
      .update({'is_active': isActive})
      .eq('id', id);
}
