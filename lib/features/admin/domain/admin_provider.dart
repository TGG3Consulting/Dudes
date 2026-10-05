import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'admin_models.dart';
import '../../bonuses/domain/bonus_models.dart';
import '../../shop/domain/shop_models.dart';
export '../../bonuses/domain/bonus_models.dart' show LoyaltyTier;

// All products (active + inactive) for admin panel
final adminAllProductsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final data = await Supabase.instance.client
      .from('products')
      .select()
      .order('name');
  return (data as List).map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
});

final adminClientsProvider = FutureProvider.autoDispose<List<AdminClient>>((ref) async {
  final data = await Supabase.instance.client
      .from('profiles')
      .select()
      .eq('role', 'client')
      .order('created_at', ascending: false);
  return (data as List).map((e) => AdminClient.fromJson(e as Map<String, dynamic>)).toList();
});

final adminClientProvider = FutureProvider.autoDispose.family<AdminClient?, String>((ref, id) async {
  final data = await Supabase.instance.client
      .from('profiles')
      .select()
      .eq('id', id)
      .maybeSingle();
  if (data == null) return null;
  return AdminClient.fromJson(data);
});

final adminClientTransactionsProvider =
    FutureProvider.autoDispose.family<List<BonusTransaction>, String>((ref, userId) async {
  final data = await Supabase.instance.client
      .from('bonus_transactions')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .limit(30);
  return (data as List).map((e) => BonusTransaction.fromJson(e as Map<String, dynamic>)).toList();
});

final adminAllOrdersProvider = FutureProvider.autoDispose<List<AdminOrder>>((ref) async {
  final data = await Supabase.instance.client
      .from('orders')
      .select('*, order_items(*)')
      .order('created_at', ascending: false);
  return (data as List).map((e) => AdminOrder.fromJson(e as Map<String, dynamic>)).toList();
});

final adminOrderProvider = FutureProvider.autoDispose.family<AdminOrder?, String>((ref, id) async {
  final data = await Supabase.instance.client
      .from('orders')
      .select('*, order_items(*)')
      .eq('id', id)
      .maybeSingle();
  if (data == null) return null;
  return AdminOrder.fromJson(data);
});

final adminVisitsHistoryProvider =
    FutureProvider.autoDispose<List<VisitHistoryEntry>>((ref) async {
  final data = await Supabase.instance.client
      .from('bonus_transactions')
      .select('*, profiles!user_id(full_name, phone)')
      .eq('type', 'earned')
      .order('created_at', ascending: false)
      .limit(100);
  return (data as List)
      .map((e) => VisitHistoryEntry.fromJson(e as Map<String, dynamic>))
      .toList();
});

final adminBonusThisMonthProvider = FutureProvider.autoDispose<int>((ref) async {
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1).toIso8601String();
  final data = await Supabase.instance.client
      .from('bonus_transactions')
      .select('amount')
      .eq('type', 'earned')
      .gte('created_at', startOfMonth);
  final total = (data as List).fold<double>(
    0.0,
    (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
  );
  return total.toInt();
});

final adminVisitsTodayProvider =
    FutureProvider.autoDispose<({int total, int attended})>((ref) async {
  final session = Supabase.instance.client.auth.currentSession;
  if (session == null) return (total: 0, attended: 0);
  try {
    final res = await Supabase.instance.client.functions.invoke(
      'altegio-visits-today',
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );
    if (res.data == null) return (total: 0, attended: 0);
    final d = res.data as Map<String, dynamic>;
    return (
      total: (d['total'] as int?) ?? 0,
      attended: (d['attended'] as int?) ?? 0,
    );
  } catch (_) {
    return (total: 0, attended: 0);
  }
});

final adminClientBookingsProvider =
    FutureProvider.autoDispose.family<List<ClientBooking>, String>((ref, userId) async {
  final today = DateTime.now();
  final todayIso =
      '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
  final data = await Supabase.instance.client
      .from('bookings')
      .select()
      .eq('user_id', userId)
      .gte('datetime', todayIso)
      .order('datetime');
  return (data as List)
      .map((e) => ClientBooking.fromJson(e as Map<String, dynamic>))
      .toList();
});
