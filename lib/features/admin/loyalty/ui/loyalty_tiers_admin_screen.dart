import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../bonuses/domain/bonus_provider.dart';

class LoyaltyTiersAdminScreen extends ConsumerWidget {
  const LoyaltyTiersAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider).languageCode;
    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 2),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text(context.l10n.adminBadgeLabel,
          style: AppText.caption.copyWith(color: context.c.accent)),
    );

    final tiersAsync = ref.watch(loyaltyTiersProvider);
    final tiersList = tiersAsync.valueOrNull ?? [];

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.loyaltyTiersAdminTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space5, vertical: AppSpace.space4),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Text(
                    context.l10n.loyaltyBonusRuleNote,
                    style: AppText.caption.copyWith(color: context.c.inkMuted),
                  ),
                ),
                const SizedBox(height: AppSpace.space3),

                if (tiersAsync.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.space4),
                    child: Center(child: Text(context.l10n.loading)),
                  )
                else
                  ...tiersList.asMap().entries.map((entry) {
                    final i = entry.key;
                    final tier = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.space3),
                      child: GestureDetector(
                        onTap: () => context.push(
                            '/admin/loyalty/tiers/edit?id=${tier.id}'),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpace.space4),
                          decoration: BoxDecoration(
                            color: context.c.bgRaised,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusMd),
                            border: Border.all(color: context.c.line),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: context.c.bgBase,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: context.c.line),
                                ),
                                child: Center(
                                  child: Text('${i + 1}',
                                      style: AppText.caption.copyWith(
                                          color: context.c.inkMuted)),
                                ),
                              ),
                              const SizedBox(width: AppSpace.space3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(tier.localizedName(lang),
                                        style: AppText.bodySm.copyWith(
                                            color: context.c.ink)),
                                    Text(
                                        tier.description ??
                                            context.l10n.loyaltyTierVisitsFrom(tier.minVisits),
                                        style: AppText.caption.copyWith(
                                            color: context.c.inkMuted)),
                                  ],
                                ),
                              ),
                              Text(
                                  '${tier.bonusPercent.toStringAsFixed(0)}%',
                                  style: AppText.bodySm.copyWith(
                                      color: context.c.accent)),
                              const SizedBox(width: AppSpace.space2),
                              Icon(Icons.chevron_right,
                                  size: 16, color: context.c.inkMuted),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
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
              child: ElevatedButton.icon(
                onPressed: () => context.push('/admin/loyalty/tiers/new'),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addLoyaltyTierButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

