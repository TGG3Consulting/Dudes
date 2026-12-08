import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../shop/domain/shop_provider.dart';
import '../../../shop/domain/shop_models.dart';

class ProductCategoriesScreen extends ConsumerStatefulWidget {
  const ProductCategoriesScreen({super.key});

  @override
  ConsumerState<ProductCategoriesScreen> createState() =>
      _ProductCategoriesScreenState();
}

class _ProductCategoriesScreenState
    extends ConsumerState<ProductCategoriesScreen> {
  bool _reordering = false;

  Future<void> _saveOrder(List<ProductCategory> cats) async {
    setState(() => _reordering = true);
    try {
      for (var i = 0; i < cats.length; i++) {
        await Supabase.instance.client
            .from('product_categories')
            .update({'sort_order': i})
            .eq('id', cats[i].id);
      }
      ref.invalidate(productCategoriesProvider);
    } finally {
      setState(() => _reordering = false);
    }
  }

  Future<void> _delete(ProductCategory cat) async {
    // Check if category has products
    final count = await Supabase.instance.client
        .from('products')
        .select('id')
        .eq('category_id', cat.id);
    if ((count as List).isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.cannotDeleteCategoryHasProducts),
          backgroundColor: context.c.error,
        ));
      }
      return;
    }
    await Supabase.instance.client
        .from('product_categories')
        .delete()
        .eq('id', cat.id);
    ref.invalidate(productCategoriesProvider);
  }

  void _showForm({ProductCategory? cat}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.c.bgBase,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CategoryFormSheet(
        category: cat,
        onSaved: () {
          ref.invalidate(productCategoriesProvider);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(productCategoriesProvider);
    final cats = List<ProductCategory>.from(categoriesAsync.valueOrNull ?? []);

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.categoriesTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpace.space2, vertical: 2),
              decoration: BoxDecoration(
                color: context.c.accentWash,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                border: Border.all(color: context.c.accent),
              ),
              child: Text('Admin',
                  style: AppText.caption.copyWith(color: context.c.accent)),
            ),
          ],
        ),
        actions: [
          if (_reordering)
            const Padding(
              padding: EdgeInsets.only(right: AppSpace.space4),
              child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: categoriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(context.l10n.errorWithDetails('$e'))),
              data: (_) {
                if (cats.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.category_outlined,
                            size: 48, color: context.c.inkMuted),
                        const SizedBox(height: AppSpace.space3),
                        Text(context.l10n.noCategoriesEmpty,
                            style: AppText.bodyMd
                                .copyWith(color: context.c.inkMuted)),
                        const SizedBox(height: AppSpace.space3),
                        ElevatedButton(
                          onPressed: () => _showForm(),
                          child: Text(context.l10n.addFirstCategoryButton),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpace.space5, AppSpace.space4,
                          AppSpace.space5, AppSpace.space2),
                      child: Row(
                        children: [
                          Icon(Icons.drag_indicator,
                              size: 16, color: context.c.inkMuted),
                          const SizedBox(width: AppSpace.space2),
                          Expanded(
                            child: Text(
                              context.l10n.reorderHint,
                              style: AppText.caption.copyWith(color: context.c.inkMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space5, vertical: AppSpace.space2),
                        itemCount: cats.length,
                        onReorder: (oldIdx, newIdx) {
                          if (newIdx > oldIdx) newIdx--;
                          final item = cats.removeAt(oldIdx);
                          cats.insert(newIdx, item);
                          _saveOrder(cats);
                        },
                        itemBuilder: (context, i) {
                          final cat = cats[i];
                          return Padding(
                            key: ValueKey(cat.id),
                            padding:
                                const EdgeInsets.only(bottom: AppSpace.space2),
                            child: Container(
                              decoration: BoxDecoration(
                                color: context.c.bgRaised,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radiusMd),
                                border: Border.all(color: context.c.line),
                              ),
                              child: Row(
                                children: [
                                  // Drag handle
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: AppSpace.space3),
                                    child: Icon(Icons.drag_handle, size: 20),
                                  ),

                                  // Thumbnail
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: context.c.bgBase,
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.radiusSm),
                                      border: Border.all(color: context.c.line),
                                    ),
                                    child: cat.imageUrl != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                                AppRadius.radiusSm),
                                            child: Image.network(
                                              cat.imageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Icon(Icons.category_outlined,
                                                      size: 20,
                                                      color: context.c.inkMuted),
                                            ),
                                          )
                                        : Icon(Icons.category_outlined,
                                            size: 20, color: context.c.inkMuted),
                                  ),
                                  const SizedBox(width: AppSpace.space3),

                                  // Name
                                  Expanded(
                                    child: Text(
                                      cat.localizedName(Localizations.localeOf(context).languageCode),
                                      style: AppText.bodySm
                                          .copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),

                                  // Edit button
                                  IconButton(
                                    icon: Icon(Icons.edit_outlined,
                                        size: 18, color: context.c.inkMuted),
                                    onPressed: () => _showForm(cat: cat),
                                  ),

                                  // Delete button
                                  IconButton(
                                    icon: Icon(Icons.delete_outline,
                                        size: 18, color: context.c.error),
                                    onPressed: () => _confirmDelete(cat),
                                  ),
                                  const SizedBox(width: AppSpace.space1),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Dock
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
                onPressed: () => _showForm(),
                icon: const Icon(Icons.add, size: 18),
                label: Text(context.l10n.addCategoryButton),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(ProductCategory cat) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.deleteCategoryDialogTitle),
        content: Text(context.l10n.deleteCategoryName(cat.localizedName(Localizations.localeOf(context).languageCode))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.cancelButton)),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _delete(cat);
            },
            child: Text(context.l10n.deleteButton,
                style: TextStyle(color: context.c.error)),
          ),
        ],
      ),
    );
  }
}

// ── Bottom sheet form ──────────────────────────────────────────────────────────

class _CategoryFormSheet extends StatefulWidget {
  final ProductCategory? category;
  final VoidCallback onSaved;
  const _CategoryFormSheet({this.category, required this.onSaved});

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  late final TextEditingController _nameRuCtrl;
  late final TextEditingController _nameHyCtrl;
  late final TextEditingController _nameEnCtrl;
  late final TextEditingController _imageCtrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameRuCtrl = TextEditingController(text: widget.category?.nameRu ?? widget.category?.name ?? '');
    _nameHyCtrl = TextEditingController(text: widget.category?.nameHy ?? '');
    _nameEnCtrl = TextEditingController(text: widget.category?.nameEn ?? '');
    _imageCtrl = TextEditingController(text: widget.category?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _nameRuCtrl.dispose();
    _nameHyCtrl.dispose();
    _nameEnCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nameRu = _nameRuCtrl.text.trim();
    final nameHy = _nameHyCtrl.text.trim();
    final nameEn = _nameEnCtrl.text.trim();
    if (nameRu.isEmpty) {
      setState(() => _error = context.l10n.emptyNameError);
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      final imageUrl = _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim();
      final data = {
        'name': nameRu,
        'name_ru': nameRu,
        'name_hy': nameHy,
        'name_en': nameEn,
        'image_url': imageUrl,
      };
      if (widget.category == null) {
        // Create
        final existing = await Supabase.instance.client
            .from('product_categories')
            .select('sort_order')
            .order('sort_order', ascending: false)
            .limit(1);
        final maxOrder = (existing as List).isNotEmpty
            ? ((existing.first['sort_order'] as int?) ?? 0) + 1
            : 0;
        await Supabase.instance.client.from('product_categories').insert({
          ...data,
          'sort_order': maxOrder,
        });
      } else {
        // Update
        await Supabase.instance.client
            .from('product_categories')
            .update(data)
            .eq('id', widget.category!.id);
      }
      widget.onSaved();
    } catch (e) {
      setState(() => _error = context.l10n.errorWithDetails('$e'));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageCtrl.text.trim();
    final isEdit = widget.category != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Text(
                  isEdit ? context.l10n.editCategorySheetTitle : context.l10n.newCategorySheetTitle,
                  style: AppText.bodyLg,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.space4),

            // Image preview + URL
            Row(
              children: [
                // Thumbnail preview
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: imageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                                Icons.broken_image_outlined,
                                color: context.c.error),
                          ),
                        )
                      : Icon(Icons.category_outlined,
                          color: context.c.inkMuted),
                ),
                const SizedBox(width: AppSpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.categoryPhotoLabel,
                          style: AppText.caption.copyWith(color: context.c.inkMuted)),
                      const SizedBox(height: AppSpace.space1),
                      TextField(
                        controller: _imageCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: context.l10n.categoryImageUrlHint,
                          hintStyle: AppText.caption
                              .copyWith(color: context.c.inkMuted),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusSm),
                            borderSide: BorderSide(color: context.c.line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusSm),
                            borderSide: BorderSide(color: context.c.line),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusSm),
                            borderSide:
                                BorderSide(color: context.c.accent, width: 2),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.space3, vertical: AppSpace.space2),
                        ),
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.space4),

            // Name (3 languages)
            Text(context.l10n.categoryNameLabel,
                style: AppText.caption.copyWith(color: context.c.inkMuted)),
            const SizedBox(height: AppSpace.space2),
            Container(
              decoration: BoxDecoration(
                color: context.c.bgRaised,
                borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                border: Border.all(color: context.c.line),
              ),
              child: Column(
                children: [
                  _NameLangRow(label: context.l10n.langLabelHy, controller: _nameHyCtrl, autofocus: true),
                  Container(height: 1, color: context.c.line),
                  _NameLangRow(label: context.l10n.langLabelRu, controller: _nameRuCtrl),
                  Container(height: 1, color: context.c.line),
                  _NameLangRow(label: context.l10n.langLabelEn, controller: _nameEnCtrl),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpace.space2),
              Text(_error!,
                  style: AppText.caption.copyWith(color: context.c.error)),
            ],

            const SizedBox(height: AppSpace.space5),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(isEdit ? context.l10n.save : context.l10n.create),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameLangRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool autofocus;

  const _NameLangRow({
    required this.label,
    required this.controller,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space2),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(label,
                style: AppText.caption.copyWith(color: context.c.inkMuted)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              style: AppText.bodyMd.copyWith(color: context.c.ink),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
