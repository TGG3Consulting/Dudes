import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_text.dart';
import '../../../../theme/app_metrics.dart';
import '../../domain/shop_provider.dart';
import '../../domain/shop_models.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../../core/locale/l10n_extension.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: DudesAppBar(
        leading: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        titleText: context.l10n.orderDetailTitle,
      ),
      body: orderAsync.when(
        loading: () => const Center(child: SizedBox.shrink()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: AppSpace.space2),
              Text(context.l10n.orderLoadError, style: AppText.bodyMd),
              TextButton(
                onPressed: () => ref.invalidate(orderDetailProvider(orderId)),
                child: Text(context.l10n.retry,
                    style: AppText.bodyMd.copyWith(color: context.c.accent)),
              ),
            ],
          ),
        ),
        data: (order) {
          if (order == null) {
            return Center(
                child: Text(context.l10n.orderNotFound,
                    style: AppText.bodyMd.copyWith(color: context.c.inkMuted)));
          }
          return _OrderDetailBody(order: order);
        },
      ),
    );
  }
}

class _OrderDetailBody extends StatelessWidget {
  final Order order;
  const _OrderDetailBody({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('d MMMM yyyy, HH:mm', 'ru').format(order.createdAt.toLocal());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.l10n.orderNumberPrefix(order.id.substring(0, 8).toUpperCase()),
                    style: AppText.headingMd),
              ),
              _StatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: AppSpace.space2),
          Text(dateStr, style: AppText.bodySm.copyWith(color: context.c.inkMuted)),
          if (order.phone != null) ...[
            const SizedBox(height: AppSpace.space2),
            Row(
              children: [
                Icon(Icons.phone_outlined, size: 16, color: context.c.inkMuted),
                const SizedBox(width: AppSpace.space1),
                Text(order.phone!,
                    style: AppText.bodyMd.copyWith(color: context.c.inkMuted)),
              ],
            ),
          ],
          if (order.note != null && order.note!.isNotEmpty) ...[
            const SizedBox(height: AppSpace.space2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.notes_outlined, size: 16, color: context.c.inkMuted),
                const SizedBox(width: AppSpace.space1),
                Expanded(
                    child: Text(order.note!,
                        style: AppText.bodyMd.copyWith(color: context.c.inkMuted))),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.space4),
          Text(context.l10n.orderComposition, style: AppText.bodyLg),
          const SizedBox(height: AppSpace.space3),
          if (order.items.isEmpty)
            Text(context.l10n.noItems, style: AppText.bodyMd.copyWith(color: context.c.inkMuted))
          else
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.space2),
              child: Row(
                children: [
                  Expanded(
                      child: Text('${item.productName} × ${item.quantity}',
                          style: AppText.bodyMd)),
                  Text('${item.subtotal.toInt()} AMD',
                      style: AppText.bodySm.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            )),
          const SizedBox(height: AppSpace.space3),
          Container(height: 1, color: context.c.line),
          const SizedBox(height: AppSpace.space3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.l10n.orderDetailTotal, style: AppText.label),
              Text('${order.total.toInt()} AMD',
                  style: AppText.label.copyWith(color: context.c.accent)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      'confirmed' => (context.c.successWash, context.c.success),
      'shipped' => (context.c.accentWash, context.c.accentInk),
      'delivered' => (context.c.statusDoneWash, context.c.statusDone),
      'cancelled' => (context.c.errorWash, context.c.error),
      _ => (context.c.statusPendingWash, context.c.statusPending),
    };
    final label = switch (status) {
      'confirmed' => context.l10n.orderStatusConfirmed,
      'shipped' => context.l10n.orderStatusShipped,
      'delivered' => context.l10n.orderStatusDelivered,
      'cancelled' => context.l10n.orderStatusCancelled,
      _ => context.l10n.orderStatusPending,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: AppSpace.space1),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.radiusPill)),
      child: Text(label, style: AppText.caption.copyWith(color: fg)),
    );
  }
}
