import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../theme/app_metrics.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../core/locale/l10n_extension.dart';
import '../../../core/locale/locale_provider.dart';
import '../domain/bonus_provider.dart';
import '../domain/bonus_models.dart';
import 'package:intl/intl.dart';

class BonusesScreen extends ConsumerWidget {
  const BonusesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bonusAsync = ref.watch(userBonusProvider);
    final currentTierAsync = ref.watch(currentTierProvider);
    final nextTierAsync = ref.watch(nextTierProvider);
    final txAsync = ref.watch(bonusTransactionsProvider);
    final lang = ref.watch(localeProvider).languageCode;

    return Scaffold(
      appBar: DudesAppBar(
        titleText: context.l10n.bonusesTitle,
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline, size: 20, color: context.c.ink),
            onPressed: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(context.l10n.bonusesInfoTitle, style: AppText.headingMd),
                content: Text(
                  context.l10n.bonusesInfoContent,
                  style: AppText.bodyMd,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(context.l10n.ok),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: bonusAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: context.c.error),
              const SizedBox(height: AppSpace.space3),
              Text(context.l10n.bonusesLoadError,
                  style: AppText.bodyMd.copyWith(color: context.c.error)),
              const SizedBox(height: AppSpace.space3),
              ElevatedButton(
                onPressed: () => ref.invalidate(userBonusProvider),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
        data: (userBonus) {
          final currentTier = currentTierAsync.valueOrNull;
          final nextTier = nextTierAsync.valueOrNull;

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.space5,
              vertical: AppSpace.space4,
            ),
            children: [
              _BalanceCard(
                balance: userBonus.balance,
                visitCount: userBonus.visitCount,
                currentTier: currentTier,
                nextTier: nextTier,
                lang: lang,
              ),
              const SizedBox(height: AppSpace.space4),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.push('/bonuses/tiers'),
                  child: Text(context.l10n.allLoyaltyLevelsButton),
                ),
              ),
              const SizedBox(height: AppSpace.space5),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.transactionHistory,
                      style: AppText.caption.copyWith(color: context.c.inkMuted),
                    ),
                  ),
                  Text(
                    '${DateTime.now().year}',
                    style: AppText.tabular.copyWith(color: context.c.inkMuted),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.space3),
              txAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => Text(
                  context.l10n.transactionHistoryLoadError,
                  style: AppText.bodyMd.copyWith(color: context.c.error),
                ),
                data: (txList) {
                  if (txList.isEmpty) return const _EmptyTransactions();
                  return Column(
                    children: txList
                        .asMap()
                        .entries
                        .map((e) => _TransactionRow(
                              tx: e.value,
                              isLast: e.key == txList.length - 1,
                            ))
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  final int visitCount;
  final LoyaltyTier? currentTier;
  final LoyaltyTier? nextTier;
  final String lang;

  const _BalanceCard({
    required this.balance,
    required this.visitCount,
    required this.currentTier,
    required this.nextTier,
    required this.lang,
  });

  String _fmt(double v) {
    final n = v.toInt();
    if (n >= 1000) {
      return '${n ~/ 1000} ${(n % 1000).toString().padLeft(3, '0')}';
    }
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    double progress = 0;
    String progressText = '';
    final monthLabel = DateFormat.MMM(lang).format(DateTime.now());

    if (nextTier != null && currentTier != null) {
      final from = currentTier!.minVisits;
      final to = nextTier!.minVisits;
      progress = ((visitCount - from) / (to - from)).clamp(0.0, 1.0);
      progressText = context.l10n.loyaltyProgressText(visitCount, to, nextTier!.localizedName(lang));
    }

    return Container(
      padding: const EdgeInsets.all(AppSpace.space5),
      decoration: BoxDecoration(
        color: context.c.bgInverse,
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.space2, vertical: AppSpace.space1),
                decoration: BoxDecoration(
                  color: context.c.accentWash,
                  borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                  border: Border.all(color: context.c.accent),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, size: 12, color: context.c.accent),
                    const SizedBox(width: AppSpace.space1),
                    Flexible(
                      child: Text(
                        currentTier?.localizedName(lang) ?? context.l10n.defaultTierName,
                        style: AppText.caption.copyWith(color: context.c.accent),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                context.l10n.bonusPercentPerVisit(currentTier?.bonusPercent.round() ?? 5),
                style: AppText.bodySm.copyWith(
                    color: context.c.inkInverse.withValues(alpha: 0.65)),
              ),
              const SizedBox(width: AppSpace.space2),
              Image.asset(
                Theme.of(context).brightness == Brightness.dark
                    ? 'assets/images/dudes-logo-white.png'
                    : 'assets/images/dudes-logo-black.png',
                height: 16,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.space4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _fmt(balance),
                style: AppText.amountXl.copyWith(color: context.c.inkInverse),
              ),
              const SizedBox(width: AppSpace.space2),
              Text(
                '= ${_fmt(balance)} ֏',
                style: AppText.bodyMd.copyWith(
                    color: context.c.inkInverse.withValues(alpha: 0.65)),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.space1),
          Text(
            context.l10n.bonusExchangeRateShort,
            style: AppText.caption.copyWith(
                color: context.c.inkInverse.withValues(alpha: 0.65)),
          ),
          if (nextTier != null) ...[
            const SizedBox(height: AppSpace.space4),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              child: SizedBox(
                height: 6,
                child: Stack(
                  children: [
                    Container(
                        color: context.c.inkInverse.withValues(alpha: 0.15)),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(color: context.c.accent),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.space2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    progressText,
                    style: AppText.caption.copyWith(
                        color: context.c.inkInverse.withValues(alpha: 0.75)),
                  ),
                ),
                Text(
                  monthLabel,
                  style: AppText.tabular.copyWith(
                      color: context.c.inkInverse.withValues(alpha: 0.75)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppSpace.space6),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            shape: BoxShape.circle,
            border: Border.all(color: context.c.line),
          ),
          child: Icon(Icons.monetization_on_outlined, size: 28,
              color: context.c.inkMuted),
        ),
        const SizedBox(height: AppSpace.space4),
        Text(
          context.l10n.noTransactions,
          style: AppText.bodyMd.copyWith(color: context.c.ink),
        ),
        const SizedBox(height: AppSpace.space2),
        Text(
          context.l10n.noTransactionsHint,
          textAlign: TextAlign.center,
          style: AppText.bodySm.copyWith(color: context.c.inkMuted),
        ),
        const SizedBox(height: AppSpace.space5),
        ElevatedButton(
          onPressed: () => context.push('/booking'),
          child: Text(context.l10n.bookAppointment),
        ),
        const SizedBox(height: AppSpace.space6),
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final BonusTransaction tx;
  final bool isLast;

  const _TransactionRow({required this.tx, required this.isLast});

  IconData get _icon {
    switch (tx.type) {
      case 'earned':
        return Icons.add;
      case 'redeemed':
        return Icons.remove;
      case 'admin_adjustment':
        return Icons.edit_outlined;
      default:
        return tx.isPositive ? Icons.add : Icons.remove;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = tx.isPositive;
    final amountColor = isPositive ? context.c.accent : context.c.ink;
    final amountPrefix = isPositive ? '+' : '−';
    final date = tx.createdAt.toLocal();
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.space3),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: context.c.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: context.c.bgRaised,
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              border: Border.all(color: context.c.line),
            ),
            child: Icon(_icon, size: 16, color: context.c.ink),
          ),
          const SizedBox(width: AppSpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description ?? switch (tx.type) {
                    'earned' => context.l10n.bonusTypeEarned,
                    'redeemed' => context.l10n.bonusTypeRedeemed,
                    'admin_adjustment' => context.l10n.bonusTypeAdjustment,
                    'expired' => context.l10n.bonusTypeExpired,
                    _ => tx.type,
                  },
                  style: AppText.bodySm.copyWith(color: context.c.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.space2),
          Text(
            '$amountPrefix${tx.amount.abs().toInt()}',
            style: AppText.amountMd.copyWith(color: amountColor),
          ),
        ],
      ),
    );
  }
}
