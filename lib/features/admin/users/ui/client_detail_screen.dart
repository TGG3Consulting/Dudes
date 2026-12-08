import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../domain/admin_models.dart';
import '../../domain/admin_provider.dart';
import '../../../bonuses/domain/bonus_models.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../../core/locale/l10n_extension.dart';

class ClientDetailScreen extends ConsumerStatefulWidget {
  final String clientId;
  const ClientDetailScreen({super.key, required this.clientId});

  @override
  ConsumerState<ClientDetailScreen> createState() =>
      _ClientDetailScreenState();
}

class _ClientDetailScreenState extends ConsumerState<ClientDetailScreen> {
  int _tab = 0;

  String _initials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _tierName(BuildContext context, int visits) {
    if (visits >= 15) return context.l10n.tierVip;
    if (visits >= 8) return context.l10n.tierHandsome;
    if (visits >= 3) return context.l10n.tierRegular;
    return context.l10n.tierNewcomer;
  }

  String _tierPercent(int visits) {
    if (visits >= 15) return '15%';
    if (visits >= 8) return '10%';
    if (visits >= 3) return '7%';
    return '5%';
  }

  @override
  Widget build(BuildContext context) {
    final clientAsync = ref.watch(adminClientProvider(widget.clientId));
    final txAsync = ref.watch(adminClientTransactionsProvider(widget.clientId));

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.clientTitle,
              style: AppText.headingSm.copyWith(color: context.c.ink),
            ),
            const SizedBox(width: AppSpace.space2),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space2, vertical: 2),
              decoration: BoxDecoration(
                color: context.c.accentWash,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                border: Border.all(color: context.c.accent),
              ),
              child: Text(
                context.l10n.adminBadgeLabel,
                style: AppText.caption.copyWith(color: context.c.accent),
              ),
            ),
          ],
        ),
      ),
      body: clientAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(
          child: Text(context.l10n.errorWithDetails('$e'),
              style: AppText.bodyMd.copyWith(color: context.c.error)),
        ),
        data: (client) {
          if (client == null) {
            return Center(
              child: Text(context.l10n.clientNotFound,
                  style: AppText.bodyMd.copyWith(color: context.c.inkMuted)),
            );
          }

          final tier = _tierName(context, client.visitCount);
          final pct = _tierPercent(client.visitCount);
          final since = DateFormat('dd.MM.yyyy').format(client.createdAt);

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminClientProvider(widget.clientId));
                    ref.invalidate(adminClientTransactionsProvider(widget.clientId));
                  },
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space5,
                      vertical: AppSpace.space4,
                    ),
                    children: [
                      // User info row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ava--lg = 56px
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: context.c.accentWash,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                _initials(client.displayName),
                                style: AppText.headingMd
                                    .copyWith(color: context.c.accent),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.space4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client.displayName,
                                  style: AppText.headingSm
                                      .copyWith(color: context.c.ink),
                                ),
                                if (client.phone != null)
                                  Text(
                                    client.phone!,
                                    style: AppText.tabular
                                        .copyWith(color: context.c.inkMuted),
                                  ),
                                Text(
                                  context.l10n.clientSinceDate(since),
                                  style: AppText.caption
                                      .copyWith(color: context.c.inkFaint),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.space4),

                      // card--inverse: tier + bonus + check
                      Container(
                        padding: const EdgeInsets.all(AppSpace.space4),
                        decoration: BoxDecoration(
                          color: context.c.bgInverse,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.l10n.tierLevelHeader,
                                        style: AppText.caption.copyWith(
                                          color: context.c.inkInverse
                                              .withValues(alpha: 0.65),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$tier · $pct',
                                        style: AppText.bodySm.copyWith(
                                          color: context.c.inkInverse,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      context.l10n.bonusesHeader,
                                      style: AppText.caption.copyWith(
                                        color: context.c.inkInverse
                                            .withValues(alpha: 0.65),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${client.bonusBalance.toInt()}',
                                      style: AppText.amountMd.copyWith(
                                          color: context.c.inkInverse),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.space4),
                            Container(
                              height: 1,
                              color: context.c.inkInverse.withValues(alpha: 0.25),
                            ),
                            const SizedBox(height: AppSpace.space4),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    context.l10n.totalVisitsLabel,
                                    style: AppText.bodySm.copyWith(
                                      color: context.c.inkInverse
                                          .withValues(alpha: 0.75),
                                    ),
                                  ),
                                ),
                                Text(
                                  '${client.visitCount}',
                                  style: AppText.amountMd
                                      .copyWith(color: context.c.inkInverse),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.space4),

                      // Tabs
                      Container(
                        decoration: BoxDecoration(
                          color: context.c.bgRaised,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusMd),
                          border: Border.all(color: context.c.line),
                        ),
                        padding: const EdgeInsets.all(AppSpace.space1),
                        child: Row(
                          children: [context.l10n.tabVisits, context.l10n.tabBonuses]
                              .asMap()
                              .entries
                              .map(
                                (e) => Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _tab = e.key),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 150),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: AppSpace.space2),
                                      decoration: BoxDecoration(
                                        color: _tab == e.key
                                            ? context.c.bgBase
                                            : context.c.bgRaised,
                                        borderRadius: BorderRadius.circular(
                                            AppRadius.radiusSm),
                                        border: _tab == e.key
                                            ? Border.all(
                                                color: context.c.line)
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          e.value,
                                          style: AppText.caption.copyWith(
                                            color: _tab == e.key
                                                ? context.c.ink
                                                : context.c.inkMuted,
                                            fontWeight: _tab == e.key
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpace.space4),

                      // Tab content
                      if (_tab == 0)
                        Center(
                          child: Text(
                            context.l10n.visitsFromAltegioNote,
                            style: AppText.bodySm
                                .copyWith(color: context.c.inkMuted),
                          ),
                        )
                      else
                        txAsync.when(
                          loading: () => const SizedBox.shrink(),
                          error: (e, _) => Text(context.l10n.errorWithDetails('$e'),
                              style: AppText.bodySm
                                  .copyWith(color: context.c.error)),
                          data: (txs) {
                            if (txs.isEmpty) {
                              return Center(
                                child: Text(context.l10n.noTransactions,
                                    style: AppText.bodyMd.copyWith(
                                        color: context.c.inkMuted)),
                              );
                            }
                            return Container(
                              decoration: BoxDecoration(
                                color: context.c.bgRaised,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radiusMd),
                                border: Border.all(color: context.c.line),
                              ),
                              child: Column(
                                children: txs.asMap().entries.map((e) {
                                  final tx = e.value;
                                  final isLast = e.key == txs.length - 1;
                                  return _TxRow(tx: tx, isLast: isLast);
                                }).toList(),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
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
                    onPressed: () =>
                        context.push('/admin/clients/${widget.clientId}/bonus'),
                    child: Text(context.l10n.adjustBonusesButton),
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

class _TxRow extends StatelessWidget {
  final BonusTransaction tx;
  final bool isLast;
  const _TxRow({required this.tx, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final isPos = tx.isPositive;
    final dateStr =
        DateFormat('dd.MM', Localizations.localeOf(context).languageCode).format(tx.createdAt.toLocal());

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space3),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: context.c.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              dateStr,
              style: AppText.tabular.copyWith(color: context.c.inkMuted),
            ),
          ),
          const SizedBox(width: AppSpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description ?? (isPos ? context.l10n.txTypeAccrual : context.l10n.txTypeDeduction),
                  style: AppText.bodySm.copyWith(
                      color: context.c.ink, fontWeight: FontWeight.w600),
                ),
                Text(
                  switch (tx.type) {
                    'earned' => context.l10n.bonusTypeEarned,
                    'redeemed' => context.l10n.bonusTypeRedeemed,
                    'admin_adjustment' => context.l10n.bonusTypeAdjustment,
                    'expired' => context.l10n.bonusTypeExpired,
                    _ => tx.type,
                  },
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
              ],
            ),
          ),
          Text(
            '${isPos ? '+' : ''}${tx.amount.toInt()}',
            style: AppText.amountMd.copyWith(
              color: isPos ? context.c.accent : context.c.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
