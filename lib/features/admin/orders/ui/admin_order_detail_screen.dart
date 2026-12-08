import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../domain/admin_provider.dart';

enum _OStatus { pending, confirmed, ready, issued }

extension _OStatusExt on _OStatus {
  String label(BuildContext context) {
    switch (this) {
      case _OStatus.pending:
        return context.l10n.orderStatusPending;
      case _OStatus.confirmed:
        return context.l10n.orderStatusConfirmed;
      case _OStatus.ready:
        return context.l10n.orderStatusReady;
      case _OStatus.issued:
        return context.l10n.orderStatusIssued;
    }
  }
}

class AdminOrderDetailScreen extends ConsumerStatefulWidget {
  final String orderId;
  const AdminOrderDetailScreen({super.key, required this.orderId});

  @override
  ConsumerState<AdminOrderDetailScreen> createState() =>
      _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState
    extends ConsumerState<AdminOrderDetailScreen> {
  bool _loading = false;

  _OStatus _statusFrom(String s) {
    switch (s) {
      case 'confirmed':
        return _OStatus.confirmed;
      case 'ready':
        return _OStatus.ready;
      case 'issued':
        return _OStatus.issued;
      default:
        return _OStatus.pending;
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _loading = true);
    try {
      await Supabase.instance.client
          .from('orders')
          .update({'status': newStatus}).eq('id', widget.orderId);
      ref.invalidate(adminOrderProvider(widget.orderId));
      ref.invalidate(adminAllOrdersProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.orderStatusUpdateError)),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmNext(_OStatus current) async {
    switch (current) {
      case _OStatus.pending:
        await _updateStatus('confirmed');
        break;
      case _OStatus.confirmed:
        await _updateStatus('ready');
        break;
      case _OStatus.ready:
        await _updateStatus('issued');
        break;
      case _OStatus.issued:
        break;
    }
  }

  String _nextActionLabel(BuildContext context, _OStatus status) {
    switch (status) {
      case _OStatus.pending:
        return context.l10n.nextActionConfirmOrder;
      case _OStatus.confirmed:
        return context.l10n.nextActionReadyForPickup;
      case _OStatus.ready:
        return context.l10n.nextActionIssuedToClient;
      case _OStatus.issued:
        return context.l10n.nextActionAlreadyIssued;
    }
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.cancelOrderDialogTitle),
        content: Text(ctx.l10n.cancelOrderDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.cancelOrderDialogBack),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: ctx.c.error),
            child: Text(ctx.l10n.cancelOrderDialogConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) await _updateStatus('cancelled');
  }

  Widget _statusBadge(BuildContext context, _OStatus status,
      {bool active = false}) {
    Color bg;
    Color border;
    Color text;
    switch (status) {
      case _OStatus.pending:
        bg = context.c.accentWash;
        border = context.c.accent;
        text = context.c.accent;
        break;
      case _OStatus.confirmed:
      case _OStatus.ready:
        bg = context.c.successWash;
        border = context.c.success;
        text = context.c.success;
        break;
      case _OStatus.issued:
        bg = context.c.bgRaised;
        border = context.c.line;
        text = context.c.inkMuted;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: border),
      ),
      child: Text(status.label(context),
          style: AppText.caption.copyWith(color: text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(adminOrderProvider(widget.orderId));
    final order = orderAsync.valueOrNull;

    final currentStatus =
        order != null ? _statusFrom(order.status) : _OStatus.pending;
    final isCancelled = order?.status == 'cancelled';
    final isIssued = currentStatus == _OStatus.issued;

    final shortId = widget.orderId.split('-').first;
    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 2),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text('Admin',
          style: AppText.caption.copyWith(color: context.c.accent)),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.orderNumberPrefix(shortId),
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
                // Client card
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: context.c.accentWash,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(Icons.person_outline,
                              size: 18, color: context.c.accent),
                        ),
                      ),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                order?.phone ?? context.l10n.defaultClientName,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          size: 16, color: context.c.inkMuted),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Items card
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      if (order != null) ...[
                        ...order.items.asMap().entries.map((e) {
                          final idx = e.key;
                          final item = e.value;
                          return Column(
                            children: [
                              _ItemRow(
                                name: item.productName,
                                qty: '${item.quantity}',
                                unitPrice: '${item.price.toInt()}',
                                total:
                                    '${(item.quantity * item.price).toInt()} ֏',
                              ),
                              if (idx < order.items.length - 1)
                                Container(
                                    height: 1,
                                    color: context.c.line,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: AppSpace.space4)),
                            ],
                          );
                        }),
                        Container(
                            height: 1,
                            color: context.c.line,
                            margin: const EdgeInsets.symmetric(
                                horizontal: AppSpace.space4)),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.space4,
                              vertical: AppSpace.space3),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(context.l10n.orderTotalLabel,
                                    style: AppText.bodySm
                                        .copyWith(color: context.c.ink)),
                              ),
                              Text('${order.total.toInt()} ֏',
                                  style: AppText.amountMd
                                      .copyWith(color: context.c.ink)),
                            ],
                          ),
                        ),
                      ] else
                        Padding(
                          padding: const EdgeInsets.all(AppSpace.space4),
                          child: Text(context.l10n.loading,
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Info card
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _KVRow(label: context.l10n.paymentLabel, value: context.l10n.paymentValue),
                      _KVRow(label: context.l10n.pickupLabel, value: context.l10n.noSalonSelected),
                      if (order != null) ...[
                        _KVRow(
                            label: context.l10n.createdLabel,
                            value:
                                '${order.createdAt.day.toString().padLeft(2, '0')}.${order.createdAt.month.toString().padLeft(2, '0')} · ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}'),
                        _KVRow(
                            label: context.l10n.orderNoteLabel,
                            value: order.note ?? '—',
                            isLast: true),
                      ] else ...[
                        _KVRow(label: context.l10n.createdLabel, value: '—'),
                        _KVRow(
                            label: context.l10n.orderNoteLabel, value: '—', isLast: true),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Status chain
                Text(context.l10n.statusSectionHeader,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: AppSpace.space2,
                  children: _OStatus.values.expand((s) {
                    final isLast = s == _OStatus.issued;
                    return [
                      _statusBadge(context, s,
                          active: s == currentStatus),
                      if (!isLast)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.space1),
                          child: Icon(Icons.chevron_right,
                              size: 14, color: context.c.inkFaint),
                        ),
                    ];
                  }).toList(),
                ),
                const SizedBox(height: AppSpace.space3),

                // Push note card
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.notifications_outlined,
                          size: 20, color: context.c.inkMuted),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Text(
                          context.l10n.pushNoteText,
                          style:
                              AppText.caption.copyWith(color: context.c.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ),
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isCancelled && !isIssued) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : () => _confirmNext(currentStatus),
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_nextActionLabel(context, currentStatus)),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _loading ? null : _cancelOrder,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.c.error,
                        side: BorderSide(color: context.c.error),
                        minimumSize: const Size(0, AppSpace.space10),
                        textStyle: AppText.bodySm.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 13.0 * 0.04,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space4),
                      ),
                      child: Text(context.l10n.cancelOrderButton),
                    ),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpace.space3),
                    decoration: BoxDecoration(
                      color: isCancelled
                          ? context.c.errorWash
                          : context.c.successWash,
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    ),
                    child: Text(
                      isCancelled ? context.l10n.orderCancelledStatus : context.l10n.orderIssuedStatus,
                      textAlign: TextAlign.center,
                      style: AppText.bodyMd.copyWith(
                        color: isCancelled
                            ? context.c.error
                            : context.c.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final String name;
  final String qty;
  final String unitPrice;
  final String total;

  const _ItemRow({
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space3),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.c.bgBase,
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              border: Border.all(color: context.c.line),
            ),
            child: Center(
              child: Icon(Icons.inventory_2_outlined,
                  size: 16, color: context.c.inkMuted),
            ),
          ),
          const SizedBox(width: AppSpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: AppText.bodySm.copyWith(color: context.c.ink)),
                Text('$qty × $unitPrice ֏',
                    style: AppText.caption.copyWith(color: context.c.inkMuted)),
              ],
            ),
          ),
          Text(total,
              style: AppText.tabular.copyWith(color: context.c.ink)),
        ],
      ),
    );
  }
}

class _KVRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _KVRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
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
          Expanded(
            child: Text(label,
                style: AppText.caption.copyWith(color: context.c.inkMuted)),
          ),
          const SizedBox(width: AppSpace.space3),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.bodySm.copyWith(color: context.c.ink),
            ),
          ),
        ],
      ),
    );
  }
}
