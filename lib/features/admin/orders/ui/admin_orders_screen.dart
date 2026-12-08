import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../domain/admin_models.dart';
import '../../domain/admin_provider.dart';

enum _OrderStatus { pending, confirmed, ready, issued, cancelled }

extension _OrderStatusExt on _OrderStatus {
  String label(BuildContext context) {
    switch (this) {
      case _OrderStatus.pending:
        return context.l10n.orderStatusPending;
      case _OrderStatus.confirmed:
        return context.l10n.orderStatusConfirmed;
      case _OrderStatus.ready:
        return context.l10n.orderStatusReady;
      case _OrderStatus.issued:
        return context.l10n.orderStatusIssued;
      case _OrderStatus.cancelled:
        return context.l10n.orderStatusCancelled;
    }
  }

  String filterLabel(BuildContext context) {
    switch (this) {
      case _OrderStatus.pending:
        return context.l10n.filterLabelPending;
      case _OrderStatus.confirmed:
        return context.l10n.filterLabelConfirmed;
      case _OrderStatus.ready:
        return context.l10n.filterLabelReady;
      case _OrderStatus.issued:
        return context.l10n.filterLabelIssued;
      case _OrderStatus.cancelled:
        return context.l10n.filterLabelCancelled;
    }
  }

  String get dbValue => name;
}

_OrderStatus _statusFromString(String s) {
  switch (s) {
    case 'confirmed':
      return _OrderStatus.confirmed;
    case 'ready':
      return _OrderStatus.ready;
    case 'issued':
      return _OrderStatus.issued;
    case 'cancelled':
      return _OrderStatus.cancelled;
    default:
      return _OrderStatus.pending;
  }
}

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  _OrderStatus _filter = _OrderStatus.pending;

  List<AdminOrder> _filtered(List<AdminOrder> all) {
    if (_filter == _OrderStatus.pending) {
      return all
          .where((o) =>
              o.status == 'pending' ||
              o.status == 'confirmed' ||
              o.status == 'ready' ||
              o.status == 'cancelled')
          .toList();
    }
    return all.where((o) => o.status == _filter.dbValue).toList();
  }

  int _pendingCount(List<AdminOrder> all) =>
      all.where((o) => o.status == 'pending').length;

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(adminAllOrdersProvider);
    final allOrders = ordersAsync.valueOrNull ?? [];
    final orders = _filtered(allOrders);
    final pending = _pendingCount(allOrders);

    Widget countBadge = Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 2),
      decoration: BoxDecoration(
        color: context.c.accent,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Text(
        '$pending',
        style: AppText.caption.copyWith(color: context.c.onAccent),
      ),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.adminOrdersTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            countBadge,
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, size: 20, color: context.c.ink),
            onPressed: () {},
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space5, vertical: AppSpace.space4),
        children: [
          // Status chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _OrderStatus.values
                  .where((s) => s != _OrderStatus.cancelled)
                  .map((s) {
                final isOn = _filter == s;
                final count = s == _OrderStatus.pending ? ' · $pending' : '';
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpace.space2),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.space3,
                          vertical: AppSpace.space2),
                      decoration: BoxDecoration(
                        color: isOn ? context.c.bgInverse : context.c.bgRaised,
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusPill),
                        border:
                            isOn ? null : Border.all(color: context.c.line),
                      ),
                      child: Text(
                        '${s.filterLabel(context)}$count',
                        style: AppText.caption.copyWith(
                          color:
                              isOn ? context.c.inkInverse : context.c.ink,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpace.space3),

          if (ordersAsync.isLoading)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: AppSpace.space4),
              child: Center(
                child: Text(context.l10n.loading,
                    style: AppText.bodySm
                        .copyWith(color: context.c.inkMuted)),
              ),
            )
          else if (orders.isEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: AppSpace.space4),
              child: Text(context.l10n.noOrders,
                  style:
                      AppText.bodySm.copyWith(color: context.c.inkMuted)),
            )
          else
            ...orders.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.space3),
                  child: _OrderCard(order: e.value, isFirst: e.key == 0),
                )),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final AdminOrder order;
  final bool isFirst;

  const _OrderCard({required this.order, this.isFirst = false});

  Widget _badge(BuildContext context, _OrderStatus status) {
    Color bg;
    Color border;
    Color text;
    switch (status) {
      case _OrderStatus.pending:
        bg = context.c.accentWash;
        border = context.c.accent;
        text = context.c.accent;
        break;
      case _OrderStatus.confirmed:
      case _OrderStatus.ready:
        bg = context.c.successWash;
        border = context.c.success;
        text = context.c.success;
        break;
      case _OrderStatus.issued:
        bg = context.c.bgRaised;
        border = context.c.line;
        text = context.c.inkMuted;
        break;
      case _OrderStatus.cancelled:
        bg = context.c.errorWash;
        border = context.c.error;
        text = context.c.error;
        break;
    }
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpace.space2, vertical: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: border),
      ),
      child: Text(status.label(context), style: AppText.caption.copyWith(color: text)),
    );
  }

  String _fmtDate(DateTime dt, BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${DateFormat('d MMM', lang).format(dt)} · $h:$m';
  }

  String _itemsLabel() {
    if (order.items.isEmpty) return '—';
    return order.items.map((i) => i.productName).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final status = _statusFromString(order.status);
    final isCancelled = status == _OrderStatus.cancelled;
    final isHighlighted = isFirst && status == _OrderStatus.pending;

    Widget card = GestureDetector(
      onTap: () => context.push('/admin/orders/${order.id}'),
      child: Container(
      padding: const EdgeInsets.all(AppSpace.space4),
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(
          color: isHighlighted ? context.c.accent : context.c.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpace.space2,
                      runSpacing: AppSpace.space1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('№ ${order.id.substring(0, 8)}',
                            style:
                                AppText.bodySm.copyWith(color: context.c.ink)),
                        _badge(context, status),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.phone ?? context.l10n.defaultClientName} · ${_itemsLabel()}',
                      style: AppText.caption.copyWith(color: context.c.inkMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _fmtDate(order.createdAt, context),
                      style:
                          AppText.caption.copyWith(color: context.c.inkFaint),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.space2),
              Text(
                '${order.total.toInt()} ֏',
                style: AppText.amountMd.copyWith(
                  color: context.c.ink,
                  decoration:
                      isCancelled ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ),
          if (isHighlighted) ...[
            const SizedBox(height: AppSpace.space4),
            Row(
              children: [
                // btn--primary btn--sm
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.push('/admin/orders/${order.id}'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, AppSpace.space10),
                      textStyle: AppText.bodySm.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 13.0 * 0.04,
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.space4),
                    ),
                    child: Text(context.l10n.confirmOrderButton),
                  ),
                ),
                const SizedBox(width: AppSpace.space2),
                // btn--ghost btn--sm
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push('/admin/orders/${order.id}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppSpace.space10),
                      textStyle: AppText.bodySm.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 13.0 * 0.04,
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.space4),
                    ),
                    child: Text(context.l10n.openOrderButton),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
    );

    if (isCancelled) {
      return Opacity(opacity: 0.75, child: card);
    }
    return card;
  }
}
