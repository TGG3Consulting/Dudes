import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_text.dart';
import '../../../../theme/app_metrics.dart';
import '../../domain/shop_provider.dart';
import '../../domain/shop_models.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../../core/locale/l10n_extension.dart';

class ProductListScreen extends ConsumerWidget {
  final String categoryId;
  final String? categoryName;

  const ProductListScreen({super.key, required this.categoryId, this.categoryName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsByCategoryProvider(categoryId));
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      appBar: DudesAppBar(
        leading: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        titleText: categoryName ?? context.l10n.productsFallbackTitle,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => context.push('/cart'),
              ),
              if (cartCount > 0)
                Positioned(
                  right: AppSpace.space2,
                  top: AppSpace.space2,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpace.space1),
                    decoration: BoxDecoration(color: context.c.accent, shape: BoxShape.circle),
                    child: Text('$cartCount',
                        style: AppText.caption.copyWith(color: context.c.onAccent)),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: SizedBox.shrink()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: AppSpace.space2),
              Text(context.l10n.productsLoadError, style: AppText.bodyMd),
              TextButton(
                onPressed: () => ref.invalidate(productsByCategoryProvider(categoryId)),
                child: Text(context.l10n.retry, style: AppText.bodyMd.copyWith(color: context.c.accent)),
              ),
            ],
          ),
        ),
        data: (products) {
          if (products.isEmpty) {
            return Center(
              child: Text(context.l10n.categoryEmpty,
                  style: AppText.bodyMd.copyWith(color: context.c.inkMuted)),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(AppSpace.space4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpace.space3,
              mainAxisSpacing: AppSpace.space3,
              childAspectRatio: 0.72,
            ),
            itemCount: products.length,
            itemBuilder: (context, i) => _ProductCard(product: products[i]),
          );
        },
      ),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final inCart = cartItems.any((i) => i.product.id == product.id);

    return Container(
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        border: Border.all(color: context.c.line),
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
        onTap: () => context.push('/shop/product/${product.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: product.images.isNotEmpty
                  ? Image.network(product.images.first, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(context))
                  : _placeholder(context),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.space2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: AppText.bodySm.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppSpace.space1),
                  Text('${product.price.toInt()} AMD',
                      style: AppText.amountMd.copyWith(color: context.c.accent)),
                  const SizedBox(height: AppSpace.space1),
                  if (product.inStock)
                    // btn--primary btn--sm btn--wide
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, AppSpace.space10),
                        textStyle: AppText.bodySm.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 13.0 * 0.04,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space4),
                      ),
                      onPressed: () =>
                          ref.read(cartProvider.notifier).add(product),
                      child: Text(inCart ? context.l10n.addMoreToCart : context.l10n.addToCart),
                    )
                  else
                    // badge--out: нет в наличии
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 22,
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: context.c.lineStrong),
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusPill),
                        ),
                        child: Text(
                          context.l10n.outOfStock,
                          style: AppText.caption
                              .copyWith(color: context.c.inkMuted),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) => Container(
        color: context.c.bgRaised,
        child: Icon(Icons.inventory_2_outlined, size: 40, color: context.c.inkMuted),
      );
}
