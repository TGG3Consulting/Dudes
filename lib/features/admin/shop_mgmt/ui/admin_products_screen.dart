import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../shop/domain/shop_provider.dart';
import '../../../shop/domain/shop_models.dart';
import '../../domain/admin_provider.dart';

class AdminProductsScreen extends ConsumerStatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  ConsumerState<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends ConsumerState<AdminProductsScreen> {
  String _search = '';
  String? _filterCategoryId; // null = Все
  bool _syncing = false;
  String? _syncResult;
  bool? _syncSuccess;

  Future<void> _syncProducts() async {
    setState(() { _syncing = true; _syncResult = null; });
    try {
      final session = Supabase.instance.client.auth.currentSession;
      final res = await Supabase.instance.client.functions.invoke(
        'altegio-sync-products',
        headers: session != null ? {'Authorization': 'Bearer ${session.accessToken}'} : {},
        body: {},
      );
      final data = res.data as Map<String, dynamic>?;
      if (data?['success'] == true) {
        ref.invalidate(adminAllProductsProvider);
        setState(() {
          _syncSuccess = true;
          _syncResult = context.l10n.syncResultSuccess(data!['synced'], data['total']);
        });
      } else {
        setState(() {
          _syncSuccess = false;
          _syncResult = context.l10n.syncErrorLabel;
        });
      }
    } catch (e) {
      setState(() {
        _syncSuccess = false;
        _syncResult = context.l10n.errorWithDetails('$e');
      });
    } finally {
      setState(() => _syncing = false);
    }
  }

  Future<void> _toggleVisible(Product product, bool value) async {
    await Supabase.instance.client
        .from('products')
        .update({'is_active': value})
        .eq('id', product.id);
    ref.invalidate(adminAllProductsProvider);
  }

  Future<void> _setCategory(Product product, String? categoryId) async {
    await Supabase.instance.client
        .from('products')
        .update({'category_id': categoryId})
        .eq('id', product.id);
    ref.invalidate(adminAllProductsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(adminAllProductsProvider);
    final categoriesAsync = ref.watch(productCategoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];
    final allProducts = productsAsync.valueOrNull ?? [];

    final filtered = allProducts.where((p) {
      final matchSearch = _search.isEmpty ||
          p.name.toLowerCase().contains(_search.toLowerCase());
      final matchCat = _filterCategoryId == null || p.categoryId == _filterCategoryId;
      return matchSearch && matchCat;
    }).toList();

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.adminProductsTitle, style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.space2, vertical: 2),
              decoration: BoxDecoration(
                color: context.c.accentWash,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                border: Border.all(color: context.c.accent),
              ),
              child: Text('Admin', style: AppText.caption.copyWith(color: context.c.accent)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.categoriesNavLink,
            icon: Icon(Icons.category_outlined, color: context.c.accent),
            onPressed: () => context.push('/admin/categories'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(context.l10n.errorWithDetails('$e'))),
              data: (_) => ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.space5, vertical: AppSpace.space4),
                children: [
                  // Search
                  Container(
                    decoration: BoxDecoration(
                      color: context.c.bgRaised,
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      border: Border.all(color: context.c.line),
                    ),
                    child: TextField(
                      style: AppText.bodyMd.copyWith(color: context.c.ink),
                      decoration: InputDecoration(
                        hintText: context.l10n.searchByNameHint,
                        hintStyle: AppText.bodyMd.copyWith(color: context.c.inkMuted),
                        prefixIcon: Icon(Icons.search, size: 20, color: context.c.inkMuted),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space4, vertical: AppSpace.space3),
                      ),
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space3),

                  // Category filter chips
                  if (categories.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _chip(context, context.l10n.filterChipAll, _filterCategoryId == null,
                              () => setState(() => _filterCategoryId = null)),
                          ...categories.map((c) => _chip(
                                context,
                                c.localizedName(Localizations.localeOf(context).languageCode),
                                _filterCategoryId == c.id,
                                () => setState(() => _filterCategoryId = c.id),
                              )),
                        ],
                      ),
                    ),
                  if (categories.isNotEmpty) const SizedBox(height: AppSpace.space3),

                  // Sync result
                  if (_syncResult != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpace.space3),
                      decoration: BoxDecoration(
                        color: (_syncSuccess ?? false)
                            ? context.c.success.withAlpha(20)
                            : context.c.error.withAlpha(20),
                        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(
                          color: (_syncSuccess ?? false)
                              ? context.c.success
                              : context.c.error,
                        ),
                      ),
                      child: Text(_syncResult!,
                          style: AppText.caption.copyWith(
                            color: (_syncSuccess ?? false)
                                ? context.c.success
                                : context.c.error,
                          )),
                    ),
                    const SizedBox(height: AppSpace.space3),
                  ],

                  // Empty state
                  if (filtered.isEmpty && !_syncing)
                    Container(
                      padding: const EdgeInsets.all(AppSpace.space6),
                      child: Column(
                        children: [
                          Icon(Icons.inventory_2_outlined,
                              size: 48, color: context.c.inkMuted),
                          const SizedBox(height: AppSpace.space3),
                          Text(
                            allProducts.isEmpty
                                ? context.l10n.syncPromptEmpty
                                : context.l10n.nothingFound,
                            style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                  // Product cards
                  ...filtered.map((p) {
                    final catName = categories
                        .where((c) => c.id == p.categoryId)
                        .map((c) => c.name)
                        .firstOrNull;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.space3),
                      child: Opacity(
                        opacity: p.isActive ? 1.0 : 0.55,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpace.space4),
                          decoration: BoxDecoration(
                            color: context.c.bgRaised,
                            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                            border: Border.all(color: context.c.line),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Thumbnail
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: context.c.bgBase,
                                  borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                                  border: Border.all(color: context.c.line),
                                ),
                                child: p.images.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                                        child: Image.network(p.images.first,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Icon(
                                                Icons.inventory_2_outlined,
                                                size: 20,
                                                color: context.c.inkMuted)),
                                      )
                                    : Icon(Icons.inventory_2_outlined,
                                        size: 20, color: context.c.inkMuted),
                              ),
                              const SizedBox(width: AppSpace.space3),

                              // Info + category picker
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.name,
                                        style: AppText.bodySm
                                            .copyWith(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text(
                                      context.l10n.productPriceStockFormat(p.price.toInt(), p.stock),
                                      style: AppText.caption
                                          .copyWith(color: context.c.inkMuted),
                                    ),
                                    const SizedBox(height: AppSpace.space2),
                                    // Category dropdown
                                    if (categories.isNotEmpty)
                                      _CategoryPicker(
                                        categories: categories,
                                        selectedId: p.categoryId,
                                        onChanged: (id) => _setCategory(p, id),
                                      ),
                                  ],
                                ),
                              ),

                              // Visibility toggle
                              Switch(
                                value: p.isActive,
                                onChanged: (v) => _toggleVisible(p, v),
                                activeColor: context.c.accent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: AppSpace.space2),
                  Container(
                    padding: const EdgeInsets.all(AppSpace.space3),
                    decoration: BoxDecoration(
                      color: context.c.bgRaised,
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      border: Border.all(color: context.c.line),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, size: 18, color: context.c.inkMuted),
                        const SizedBox(width: AppSpace.space2),
                        Expanded(
                          child: Text(
                            context.l10n.productVisibilityHint,
                            style: AppText.caption.copyWith(color: context.c.inkMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Dock — Sync button
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpace.space5, AppSpace.space3,
              AppSpace.space5,
              AppSpace.space5 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: context.c.bgBase,
              border: Border(top: BorderSide(color: context.c.line)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _syncing ? null : _syncProducts,
                icon: _syncing
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.sync, size: 18),
                label: Text(_syncing ? context.l10n.syncInProgress : context.l10n.syncFromAltegioButton),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpace.space2),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.space3, vertical: AppSpace.space2),
          decoration: BoxDecoration(
            color: active ? context.c.bgInverse : context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusPill),
            border: active ? null : Border.all(color: context.c.line),
          ),
          child: Text(label,
              style: AppText.caption.copyWith(
                  color: active ? context.c.inkInverse : context.c.ink)),
        ),
      ),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  final List<ProductCategory> categories;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  const _CategoryPicker({
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final selected = categories.where((c) => c.id == selectedId).firstOrNull;
    return PopupMenuButton<String?>(
      onSelected: onChanged,
      padding: EdgeInsets.zero,
      itemBuilder: (_) => [
        PopupMenuItem<String?>(
          value: null,
          child: Text(context.l10n.noCategoryOption,
              style: AppText.caption.copyWith(color: context.c.inkMuted)),
        ),
        ...categories.map((c) => PopupMenuItem<String?>(
              value: c.id,
              child: Text(c.localizedName(language), style: AppText.caption),
            )),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space2, vertical: AppSpace.space1),
        decoration: BoxDecoration(
          color: context.c.bgBase,
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
          border: Border.all(color: context.c.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                selected?.localizedName(language) ?? context.l10n.noCategoryOption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(
                  color: selected != null ? context.c.ink : context.c.inkMuted,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more, size: 14, color: context.c.inkMuted),
          ],
        ),
      ),
    );
  }
}
