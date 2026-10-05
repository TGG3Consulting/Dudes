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

class ProductDetailScreen extends ConsumerWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productProvider(productId));

    return Scaffold(
      appBar: DudesAppBar(
        leading: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        actions: [
          _CartBadge(),
        ],
      ),
      body: productAsync.when(
        loading: () => const Center(child: SizedBox.shrink()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: AppSpace.space2),
              Text(context.l10n.productLoadError, style: AppText.bodyMd),
              TextButton(
                onPressed: () => ref.invalidate(productProvider(productId)),
                child: Text(context.l10n.retry,
                    style: AppText.bodyMd.copyWith(color: context.c.accent)),
              ),
            ],
          ),
        ),
        data: (product) {
          if (product == null) {
            return Center(
                child: Text(context.l10n.productNotFound,
                    style: AppText.bodyMd.copyWith(color: context.c.inkMuted)));
          }
          return _ProductDetail(product: product);
        },
      ),
    );
  }
}

class _ProductDetail extends ConsumerStatefulWidget {
  final Product product;
  const _ProductDetail({required this.product});

  @override
  ConsumerState<_ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends ConsumerState<_ProductDetail> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final inCart = cartItems.any((i) => i.product.id == widget.product.id);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: widget.product.images.isNotEmpty
                      ? Image.network(widget.product.images.first, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholder(context))
                      : _placeholder(context),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.product.name, style: AppText.headingMd),
                      const SizedBox(height: AppSpace.space2),
                      Text('${widget.product.price.toInt()} AMD',
                          style: AppText.amountMd.copyWith(color: context.c.accent)),
                      const SizedBox(height: AppSpace.space4),
                      if (widget.product.description != null) ...[
                        Text(widget.product.description!,
                            style: AppText.bodyMd.copyWith(
                                color: context.c.inkMuted, height: 1.5)),
                        const SizedBox(height: AppSpace.space4),
                      ],
                      Text(
                        widget.product.inStock
                            ? context.l10n.inStockCount(widget.product.stock)
                            : context.l10n.outOfStockLabel,
                        style: AppText.bodyMd.copyWith(
                          color: widget.product.inStock
                              ? context.c.success
                              : context.c.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.product.inStock)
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
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: context.c.line),
                    borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                      ),
                      Text('$_quantity',
                          style: AppText.bodyLg),
                      IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: _quantity < widget.product.stock
                            ? () => setState(() => _quantity++)
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.space3),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      for (var i = 0; i < _quantity; i++) {
                        ref.read(cartProvider.notifier).add(widget.product);
                      }
                    },
                    child: Text(inCart ? context.l10n.addMoreToCartFull : context.l10n.addToCartFull),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _placeholder(BuildContext context) => Container(
        color: context.c.bgRaised,
        child: Icon(Icons.inventory_2_outlined, size: 64, color: context.c.inkMuted),
      );
}

class _CartBadge extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartItemCountProvider);
    return Stack(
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
                  style: AppText.caption.copyWith(
                      color: context.c.onAccent,
                      fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}
