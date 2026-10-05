import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../domain/bonus_provider.dart';
import '../domain/bonus_models.dart';

class LoyaltyTiersScreen extends ConsumerWidget {
  const LoyaltyTiersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiersAsync = ref.watch(loyaltyTiersProvider);
    final bonusAsync = ref.watch(userBonusProvider);
    final currentTierAsync = ref.watch(currentTierProvider);
    final nextTierAsync = ref.watch(nextTierProvider);

    return Scaffold(
      appBar: const DudesAppBar(
        leading: DudesBackButton(),
        titleText: 'УРОВНИ',
      ),
      body: tiersAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: AppSpace.space3),
              const Text('Не удалось загрузить уровни'),
              const SizedBox(height: AppSpace.space3),
              ElevatedButton(
                onPressed: () => ref.invalidate(loyaltyTiersProvider),
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
        data: (tiers) {
          final visitCount = bonusAsync.valueOrNull?.visitCount ?? 0;
          final currentTier = currentTierAsync.valueOrNull;
          final nextTier = nextTierAsync.valueOrNull;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.space5,
                    vertical: AppSpace.space4,
                  ),
                  children: [
                    Text(
                      'Чем больше визитов, тем выше процент возврата. Уровень пересчитывается автоматически.',
                      style: AppText.bodyMd.copyWith(color: context.c.inkMuted),
                    ),
                    const SizedBox(height: AppSpace.space4),
                    ...tiers.asMap().entries.expand((entry) {
                      final i = entry.key;
                      final tier = entry.value;
                      final isCurrent = currentTier?.id == tier.id;
                      final isPast =
                          visitCount >= tier.minVisits && !isCurrent;
                      final isFuture = !isCurrent && !isPast;
                      return [
                        _TierRow(
                          tier: tier,
                          index: i,
                          isCurrent: isCurrent,
                          isFuture: isFuture,
                        ),
                        if (i < tiers.length - 1)
                          const SizedBox(height: AppSpace.space3),
                      ];
                    }),
                    const SizedBox(height: AppSpace.space4),
                    // Info card
                    Container(
                      padding: const EdgeInsets.all(AppSpace.space4),
                      decoration: BoxDecoration(
                        color: context.c.bgRaised,
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(color: context.c.line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline,
                              size: 20, color: context.c.inkMuted),
                          const SizedBox(width: AppSpace.space3),
                          Expanded(
                            child: Text(
                              '1 балл = 1 ֏ скидки на стрижку. Списать можно на кассе, сказав администратору сумму.',
                              style: AppText.bodySm
                                  .copyWith(color: context.c.inkMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (nextTier != null) ...[
                      const SizedBox(height: AppSpace.space3),
                      Container(
                        padding: const EdgeInsets.all(AppSpace.space4),
                        decoration: BoxDecoration(
                          color: context.c.bgInverse,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusMd),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ДО ${nextTier.name.toUpperCase()} ОСТАЛОСЬ',
                                    style: AppText.caption.copyWith(
                                      color: context.c.inkInverse
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpace.space1),
                                  Text(
                                    '${nextTier.minVisits - visitCount} визитов',
                                    style: AppText.amountMd
                                        .copyWith(color: context.c.inkInverse),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'в этом месяце',
                              style: AppText.bodySm.copyWith(
                                color: context.c.inkInverse
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Dock
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.space5,
                  AppSpace.space3,
                  AppSpace.space5,
                  AppSpace.space5 + MediaQuery.of(context).padding.bottom,
                ),
                decoration: BoxDecoration(
                  color: context.c.bgBase,
                  border: Border(top: BorderSide(color: context.c.line)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.push('/booking'),
                    child: const Text('ЗАПИСАТЬСЯ'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  final LoyaltyTier tier;
  final int index;
  final bool isCurrent;
  final bool isFuture;

  const _TierRow({
    required this.tier,
    required this.index,
    required this.isCurrent,
    required this.isFuture,
  });

  @override
  Widget build(BuildContext context) {
    final inkColor =
        isFuture ? context.c.inkMuted : context.c.ink;
    final percentColor =
        isCurrent ? context.c.accent : context.c.inkMuted;

    return Row(
      children: [
        // Avatar
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isCurrent ? context.c.accent : context.c.bgRaised,
            shape: BoxShape.circle,
            border: Border.all(
              color: isCurrent ? context.c.accent : context.c.line,
            ),
          ),
          child: Center(
            child: isCurrent
                ? Icon(Icons.star, size: 16, color: context.c.onAccent)
                : Text(
                    '${index + 1}',
                    style: AppText.bodySm.copyWith(
                      color: isFuture
                          ? context.c.inkFaint
                          : context.c.inkMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: AppSpace.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tier.name,
                style: AppText.bodySm.copyWith(
                  color: inkColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tier.minVisits == 0
                    ? 'С первого визита'
                    : 'от ${tier.minVisits} визитов',
                style: AppText.caption.copyWith(color: context.c.inkMuted),
              ),
            ],
          ),
        ),
        if (isCurrent) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${tier.bonusPercent.toStringAsFixed(0)}%',
                style: AppText.amountMd.copyWith(color: context.c.accent),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.space2, vertical: 2),
                decoration: BoxDecoration(
                  color: context.c.accentWash,
                  borderRadius:
                      BorderRadius.circular(AppRadius.radiusPill),
                  border: Border.all(color: context.c.accent),
                ),
                child: Text(
                  'Ваш',
                  style:
                      AppText.caption.copyWith(color: context.c.accent),
                ),
              ),
            ],
          ),
        ] else
          Text(
            '${tier.bonusPercent.toStringAsFixed(0)}%',
            style: AppText.amountMd.copyWith(color: percentColor),
          ),
      ],
    );
  }
}
