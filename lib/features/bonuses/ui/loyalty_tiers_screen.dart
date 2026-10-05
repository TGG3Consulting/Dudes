import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../core/locale/l10n_extension.dart';
import '../../../core/locale/locale_provider.dart';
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
    final lang = ref.watch(localeProvider).languageCode;

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: context.l10n.tiersTitle,
      ),
      body: tiersAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: AppSpace.space3),
              Text(context.l10n.tiersLoadError),
              const SizedBox(height: AppSpace.space3),
              ElevatedButton(
                onPressed: () => ref.invalidate(loyaltyTiersProvider),
                child: Text(context.l10n.retry),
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
                      context.l10n.tiersDescription,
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
                          lang: lang,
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
                              context.l10n.tiersInfoNote,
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
                                    context.l10n.untilNextTierLabel(nextTier.localizedName(lang).toUpperCase()),
                                    style: AppText.caption.copyWith(
                                      color: context.c.inkInverse
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpace.space1),
                                  Text(
                                    context.l10n.visitsRemainingCount(nextTier.minVisits - visitCount),
                                    style: AppText.amountMd
                                        .copyWith(color: context.c.inkInverse),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              context.l10n.thisMonth,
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
                    child: Text(context.l10n.bookAppointment),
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
  final String lang;

  const _TierRow({
    required this.tier,
    required this.index,
    required this.isCurrent,
    required this.isFuture,
    required this.lang,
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
                tier.localizedName(lang),
                style: AppText.bodySm.copyWith(
                  color: inkColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tier.minVisits == 0
                    ? context.l10n.fromFirstVisit
                    : context.l10n.fromVisitsCount(tier.minVisits),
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
                  context.l10n.yourTierBadge,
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
