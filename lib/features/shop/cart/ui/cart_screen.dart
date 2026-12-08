import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_text.dart';
import '../../../../theme/app_metrics.dart';
import '../../domain/shop_provider.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../../core/locale/l10n_extension.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(fallbackLocation: '/shop'),
        titleText: context.l10n.cartTitle,
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(dialogContext.l10n.clearCartDialogTitle),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: Text(dialogContext.l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: Text(dialogContext.l10n.clearCart),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  ref.read(cartProvider.notifier).clear();
                }
              },
              child: Text(context.l10n.clearCart),
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 72, color: context.c.inkMuted),
                  const SizedBox(height: AppSpace.space4),
                  Text(context.l10n.cartEmpty,
                      style: AppText.bodyMd.copyWith(color: context.c.inkMuted)),
                  const SizedBox(height: AppSpace.space4),
                  ElevatedButton(
                    onPressed: () => context.go('/shop'),
                    child: Text(context.l10n.goToShop),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpace.space4),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpace.space2),
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return Container(
                        decoration: BoxDecoration(
                          color: context.c.bgRaised,
                          border: Border.all(color: context.c.line),
                          borderRadius: BorderRadius.circular(AppRadius.radiusLg),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpace.space3),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                                child: SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: item.product.images.isNotEmpty
                                      ? Image.network(item.product.images.first,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                              color: context.c.bgRaised,
                                              child: Icon(Icons.inventory_2_outlined,
                                                  color: context.c.inkMuted)))
                                      : Container(
                                          color: context.c.bgRaised,
                                          child: Icon(Icons.inventory_2_outlined,
                                              color: context.c.inkMuted),
                                        ),
                                ),
                              ),
                              const SizedBox(width: AppSpace.space3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.name,
                                        style: AppText.bodySm
                                            .copyWith(fontWeight: FontWeight.w600),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: AppSpace.space1),
                                    Text(
                                        '${item.product.price.toInt()} AMD × ${item.quantity} = ${item.subtotal.toInt()} AMD',
                                        style: AppText.amountMd
                                            .copyWith(color: context.c.accent)),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: item.quantity < item.product.stock
                                        ? () => ref
                                            .read(cartProvider.notifier)
                                            .setQuantity(item.product.id, item.quantity + 1)
                                        : null,
                                  ),
                                  Text('${item.quantity}',
                                      style: AppText.bodyMd
                                          .copyWith(fontWeight: FontWeight.w700)),
                                  IconButton(
                                    icon: Icon(item.quantity == 1
                                        ? Icons.delete_outline
                                        : Icons.remove_circle_outline),
                                    onPressed: () => ref
                                        .read(cartProvider.notifier)
                                        .setQuantity(item.product.id, item.quantity - 1),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgBase,
                    boxShadow: [
                      BoxShadow(
                          color: context.c.line.withAlpha(15),
                          blurRadius: 8,
                          offset: const Offset(0, -2))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpace.space2,
                        children: [
                          Text(context.l10n.cartTotal, style: AppText.bodySm),
                          Text('${total.toInt()} AMD', style: AppText.amountMd),
                        ],
                      ),
                      const SizedBox(height: AppSpace.space2),
                      ElevatedButton(
                        onPressed: () => context.push('/checkout'),
                        child: Text(
                          context.l10n.checkout,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
