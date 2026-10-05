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

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(myOrdersProvider);

    return Scaffold(
      appBar: DudesAppBar(
        leading: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        titleText: context.l10n.myOrdersTitle,
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: SizedBox.shrink()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: AppSpace.space2),
              Text(context.l10n.ordersLoadError, style: AppText.bodyMd),
              TextButton(
                onPressed: () => ref.invalidate(myOrdersProvider),
                child: Text(context.l10n.retry,
                    style: AppText.bodyMd.copyWith(color: context.c.accent)),
              ),
            ],
          ),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 72, color: context.c.inkMuted),
                  const SizedBox(height: AppSpace.space4),
                  Text(context.l10n.noOrdersYet,
                      style: AppText.bodyMd.copyWith(color: context.c.inkMuted)),
                  const SizedBox(height: AppSpace.space4),
                  ElevatedButton(
                    onPressed: () => context.go('/shop'),
                    child: Text(context.l10n.goToShop),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myOrdersProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpace.space4),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpace.space2),
              itemBuilder: (context, i) => _OrderTile(order: orders[i]),
            ),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final Order order;
  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('d MMM yyyy, HH:mm', 'ru').format(order.createdAt.toLocal());

    return Container(
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        border: Border.all(color: context.c.line),
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
      ),
      child: InkWell(
        onTap: () => context.push('/orders/${order.id}'),
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(context.l10n.orderNumberPrefix(order.id.substring(0, 8).toUpperCase()),
                        style: AppText.bodyMd.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  _StatusChip(status: order.status),
                ],
              ),
              const SizedBox(height: AppSpace.space2),
              Text(dateStr, style: AppText.bodySm.copyWith(color: context.c.inkMuted)),
              const SizedBox(height: AppSpace.space2),
              Text('${order.total.toInt()} AMD',
                  style: AppText.amountMd.copyWith(color: context.c.accent)),
            ],
          ),
        ),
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
