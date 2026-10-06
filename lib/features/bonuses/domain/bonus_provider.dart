import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'bonus_models.dart';

final loyaltyTiersProvider = FutureProvider<List<LoyaltyTier>>((ref) async {
  final data = await Supabase.instance.client
      .from('loyalty_tiers')
      .select()
      .order('sort_order');
  return (data as List).map((e) => LoyaltyTier.fromJson(e as Map<String, dynamic>)).toList();
});

final userBonusProvider = FutureProvider.autoDispose<UserBonus>((ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return const UserBonus(balance: 0, visitCount: 0);

  final data = await Supabase.instance.client
      .from('profiles')
      .select('bonus_balance, visit_count')
      .eq('id', userId)
      .maybeSingle();

  if (data == null) return const UserBonus(balance: 0, visitCount: 0);
  return UserBonus(
    balance: (data['bonus_balance'] as num?)?.toDouble() ?? 0.0,
    visitCount: (data['visit_count'] as int?) ?? 0,
  );
});

final bonusTransactionsProvider = FutureProvider.autoDispose<List<BonusTransaction>>((ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return [];

  final data = await Supabase.instance.client
      .from('bonus_transactions')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .limit(50);
  return (data as List).map((e) => BonusTransaction.fromJson(e as Map<String, dynamic>)).toList();
});

final currentTierProvider = Provider.autoDispose<AsyncValue<LoyaltyTier?>>((ref) {
  final tiers = ref.watch(loyaltyTiersProvider);
  final bonus = ref.watch(userBonusProvider);

  return tiers.when(
    data: (tierList) => bonus.when(
      data: (userBonus) {
        if (tierList.isEmpty) return const AsyncData(null);
        LoyaltyTier current = tierList.first;
        for (final tier in tierList) {
          if (userBonus.visitCount >= tier.minVisits) current = tier;
        }
        return AsyncData(current);
      },
      loading: () => const AsyncLoading(),
      error: (e, s) => AsyncError(e, s),
    ),
    loading: () => const AsyncLoading(),
    error: (e, s) => AsyncError(e, s),
  );
});

final nextTierProvider = Provider.autoDispose<AsyncValue<LoyaltyTier?>>((ref) {
  final tiers = ref.watch(loyaltyTiersProvider);
  final bonus = ref.watch(userBonusProvider);

  return tiers.when(
    data: (tierList) => bonus.when(
      data: (userBonus) {
        if (tierList.isEmpty) return const AsyncData(null);
        for (final tier in tierList) {
          if (userBonus.visitCount < tier.minVisits) return AsyncData(tier);
        }
        return const AsyncData(null);
      },
      loading: () => const AsyncLoading(),
      error: (e, s) => AsyncError(e, s),
    ),
    loading: () => const AsyncLoading(),
    error: (e, s) => AsyncError(e, s),
  );
});

/// Returns the bonus fraction for the current user's loyalty tier (e.g. 0.05 for 5%).
/// Falls back to 0.05 if tier data is not yet loaded.
final bonusPercentProvider = Provider.autoDispose<double>((ref) {
  final tierAsync = ref.watch(currentTierProvider);
  return tierAsync.maybeWhen(
    data: (tier) => (tier?.bonusPercent ?? 5.0) / 100.0,
    orElse: () => 0.05,
  );
});
