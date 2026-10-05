import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../domain/admin_provider.dart';
import '../../../core/locale/l10n_extension.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  String _todayLabel() {
    final now = DateTime.now();
    final fmt = DateFormat('d MMMM, EEEE', 'ru');
    return "Dude's на Пушкина · ${fmt.format(now)}";
  }

  String _fmtBonuses(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}М';
    if (n >= 1000) return '${n ~/ 1000}К';
    return '$n';
  }

  String _ordersWord(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return '$n заказ';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) return '$n заказа';
    return '$n заказов';
  }

  String _dayWord(int days) {
    final mod10 = days % 10;
    final mod100 = days % 100;
    if (mod10 == 1 && mod100 != 11) return 'день';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) return 'дня';
    return 'дней';
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(adminAllOrdersProvider);
    final clientsAsync = ref.watch(adminClientsProvider);
    final bonusAsync = ref.watch(adminBonusThisMonthProvider);
    final visitsAsync = ref.watch(adminVisitsTodayProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final now = DateTime.now();
    final startOfThisMonth = DateTime(now.year, now.month, 1);
    final startOfPrevMonth = now.month == 1
        ? DateTime(now.year - 1, 12, 1)
        : DateTime(now.year, now.month - 1, 1);

    final clients = clientsAsync.valueOrNull ?? [];
    final clientCount = clients.length;
    final newThisMonth = clients.where((c) => c.createdAt.isAfter(startOfThisMonth)).length;
    final newPrevMonth = clients
        .where((c) =>
            c.createdAt.isAfter(startOfPrevMonth) &&
            c.createdAt.isBefore(startOfThisMonth))
        .length;
    final clientDelta = newThisMonth - newPrevMonth;

    final pendingList = (ordersAsync.valueOrNull ?? [])
        .where((o) => o.status == 'pending')
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final pendingOrders = pendingList.length;

    String oldestLabel = '';
    if (pendingList.isNotEmpty) {
      final diff = now.difference(pendingList.first.createdAt);
      if (diff.inDays >= 1) {
        oldestLabel = 'Самый старый ждёт ${diff.inDays} ${_dayWord(diff.inDays)}';
      } else if (diff.inHours >= 1) {
        oldestLabel = 'Самый старый ждёт ${diff.inHours} ч';
      } else {
        oldestLabel = 'Только что поступил';
      }
    }

    final bonusTotal = bonusAsync.valueOrNull ?? 0;
    final visits = visitsAsync.valueOrNull;

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              isDark
                  ? 'assets/images/dudes-logo-white.png'
                  : 'assets/images/dudes-logo-black.png',
              height: 22,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
            const SizedBox(width: AppSpace.space2),
            Text(
              context.l10n.adminTitle,
              style: AppText.headingSm.copyWith(color: context.c.ink),
            ),
            const SizedBox(width: AppSpace.space2),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.space2,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: context.c.accentWash,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                border: Border.all(color: context.c.accent),
              ),
              child: Text(
                'Admin',
                style: AppText.caption.copyWith(color: context.c.accent),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space5,
          vertical: AppSpace.space4,
        ),
        children: [
          Text(
            _todayLabel(),
            style: AppText.bodySm.copyWith(color: context.c.inkMuted),
          ),
          const SizedBox(height: AppSpace.space4),

          // 2×2 stat grid
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: context.l10n.visitsTodayLabel,
                  value: visits != null ? '${visits.attended}' : '—',
                  suffix: visits != null && visits.total > 0 ? 'из ${visits.total}' : null,
                ),
              ),
              const SizedBox(width: AppSpace.space3),
              Expanded(
                child: _StatCard(
                  label: context.l10n.newClientsMobAppLabel,
                  value: '$newThisMonth',
                  badge: newPrevMonth > 0 || newThisMonth > 0
                      ? (clientDelta >= 0 ? '+$clientDelta' : '$clientDelta')
                      : null,
                  badgeColor: clientDelta >= 0 ? context.c.success : context.c.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.space3),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: context.l10n.ordersWaitingLabel,
                  value: '$pendingOrders',
                  valueColor: pendingOrders > 0 ? context.c.accent : null,
                  accentBorder: pendingOrders > 0,
                ),
              ),
              const SizedBox(width: AppSpace.space3),
              Expanded(
                child: _StatCard(
                  label: context.l10n.bonusesThisMonthLabel,
                  value: _fmtBonuses(bonusTotal),
                ),
              ),
            ],
          ),

          // Alert card (only when there are pending orders)
          if (pendingOrders > 0) ...[
            const SizedBox(height: AppSpace.space4),
            Container(
              padding: const EdgeInsets.all(AppSpace.space4),
              decoration: BoxDecoration(
                color: context.c.bgRaised,
                borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                border: Border.all(color: context.c.accent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_outlined,
                          size: 20, color: context.c.accent),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_ordersWord(pendingOrders)} без подтверждения',
                              style: AppText.bodySm.copyWith(
                                color: context.c.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (oldestLabel.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                oldestLabel,
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.space4),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.push('/admin/orders'),
                      child: const Text('Разобрать заказы'),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpace.space5),

          Text(
            context.l10n.sectionsSectionHeader,
            style: AppText.caption.copyWith(color: context.c.inkMuted),
          ),
          const SizedBox(height: AppSpace.space3),

          // Navigation card--tight
          Container(
            decoration: BoxDecoration(
              color: context.c.bgRaised,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              border: Border.all(color: context.c.line),
            ),
            child: Column(
              children: [
                _NavRow(
                  icon: Icons.check_circle_outline,
                  label: context.l10n.navVisitConfirmation,
                  onTap: () => context.push('/admin/visits/confirm'),
                ),
                _NavRow(
                  icon: Icons.people_outline,
                  label: context.l10n.navClients,
                  onTap: () => context.push('/admin/clients'),
                  trailing: Text(
                    '$clientCount',
                    style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                  ),
                ),
                _NavRow(
                  icon: Icons.bar_chart_outlined,
                  label: context.l10n.navVisitsHistory,
                  onTap: () => context.push('/admin/visits'),
                ),
                _NavRow(
                  icon: Icons.shopping_bag_outlined,
                  label: context.l10n.navOrders,
                  onTap: () => context.push('/admin/orders'),
                  trailing: pendingOrders > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.space2, vertical: 2),
                          decoration: BoxDecoration(
                            color: context.c.accentWash,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusPill),
                            border: Border.all(color: context.c.accent),
                          ),
                          child: Text(
                            '$pendingOrders',
                            style: AppText.caption
                                .copyWith(color: context.c.accent),
                          ),
                        )
                      : null,
                ),
                _NavRow(
                  icon: Icons.inventory_2_outlined,
                  label: context.l10n.navProductsAndCategories,
                  onTap: () => context.push('/admin/products'),
                ),
                _NavRow(
                  icon: Icons.send_outlined,
                  label: context.l10n.navCampaigns,
                  onTap: () => context.push('/admin/campaigns'),
                ),
                _NavRow(
                  icon: Icons.notifications_outlined,
                  label: context.l10n.navBookingReminders,
                  onTap: () => context.push('/admin/reminders'),
                ),
                _NavRow(
                  icon: Icons.star_outline,
                  label: context.l10n.navLoyaltyLevels,
                  onTap: () => context.push('/admin/loyalty'),
                ),
                _NavRow(
                  icon: Icons.location_on_outlined,
                  label: context.l10n.navSalons,
                  onTap: () => context.push('/admin/locations'),
                ),
                _NavRow(
                  icon: Icons.tune_outlined,
                  label: context.l10n.navGeneralSettings,
                  onTap: () => context.push('/admin/settings'),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.space6),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? suffix;
  final String? badge;
  final Color? badgeColor;
  final Color? valueColor;
  final bool accentBorder;

  const _StatCard({
    required this.label,
    required this.value,
    this.suffix,
    this.badge,
    this.badgeColor,
    this.valueColor,
    this.accentBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.space4),
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(
          color: accentBorder ? context.c.accent : context.c.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppText.caption.copyWith(color: context.c.inkMuted),
          ),
          const SizedBox(height: AppSpace.space2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppText.headingLg.copyWith(
                  color: valueColor ?? context.c.ink,
                ),
              ),
              if (suffix != null) ...[
                const SizedBox(width: AppSpace.space2),
                Text(
                  suffix!,
                  style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                ),
              ],
              if (badge != null) ...[
                const SizedBox(width: AppSpace.space2),
                Text(
                  badge!,
                  style: AppText.bodySm.copyWith(
                    color: badgeColor ?? context.c.ink,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool isLast;

  const _NavRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4,
          vertical: AppSpace.space3,
        ),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: context.c.line)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: context.c.ink),
            const SizedBox(width: AppSpace.space3),
            Expanded(
              child: Text(
                label,
                style: AppText.bodyMd.copyWith(color: context.c.ink),
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: AppSpace.space2),
            ],
            Icon(Icons.chevron_right, size: 18, color: context.c.inkMuted),
          ],
        ),
      ),
    );
  }
}
