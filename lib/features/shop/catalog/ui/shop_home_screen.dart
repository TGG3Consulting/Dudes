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
import '../../../../core/locale/locale_provider.dart';

class ShopHomeScreen extends ConsumerWidget {
  const ShopHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(productCategoriesProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final lang = ref.watch(localeProvider).languageCode;

    return Scaffold(
      appBar: DudesAppBar(
        leading: Image.asset(
          Theme.of(context).brightness == Brightness.dark
              ? 'assets/images/dudes-logo-white.png'
              : 'assets/images/dudes-logo-black.png',
          height: 22,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
        titleText: context.l10n.shopTitle,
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
                    decoration: BoxDecoration(
                      color: context.c.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$cartCount',
                      style: AppText.caption.copyWith(
                        color: context.c.onAccent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: SizedBox.shrink()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48),
              const SizedBox(height: AppSpace.space2),
              Text(context.l10n.shopLoadError, style: AppText.bodyMd),
              const SizedBox(height: AppSpace.space2),
              TextButton(
                onPressed: () => ref.invalidate(productCategoriesProvider),
                child: Text(
                  context.l10n.retry,
                  style: AppText.bodyMd.copyWith(color: context.c.accent),
                ),
              ),
            ],
          ),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return Center(
              child: Text(
                context.l10n.shopComingSoon,
                style: AppText.bodyMd.copyWith(color: context.c.inkMuted),
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.space5,
              vertical: AppSpace.space4,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpace.space3,
              mainAxisSpacing: AppSpace.space3,
              childAspectRatio: 0.85,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return _CategoryCard(
                name: cat.localizedName(lang),
                imageUrl: cat.imageUrl,
                onTap: () => context.push('/shop/category/${cat.id}', extra: cat.localizedName(lang)),
              );
            },
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final VoidCallback onTap;

  const _CategoryCard({required this.name, required this.onTap, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.c.bgRaised,
      borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: imageUrl != null
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(context),
                    )
                  : _placeholder(context),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.space3),
              child: Text(
                name,
                style: AppText.bodyMd,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) => Container(
        color: context.c.bgRaised,
        child: Center(
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 32,
            color: context.c.accent,
          ),
        ),
      );
}
