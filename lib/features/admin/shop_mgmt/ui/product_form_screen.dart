import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/back_navigation.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../shop/domain/shop_provider.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final String? productId;
  const ProductFormScreen({super.key, this.productId});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  int _langIdx = 1;
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _category = '';
  bool _isAvailable = true;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(productCategoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];
    final langs = [context.l10n.langTabHay, context.l10n.langTabRus, context.l10n.langTabEng];

    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 2),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text(context.l10n.adminBadgeLabel,
          style: AppText.caption.copyWith(color: context.c.accent)),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: IconButton(
          icon: Icon(Icons.close, size: 20, color: context.c.ink),
          onPressed: () => context.popOrGo('/admin/products'),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.productFormTitle,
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
                // Photo section
                Text(context.l10n.productFormPhotosSection,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space3),
                Row(
                  children: [
                    _PhotoPlaceholder(),
                    const SizedBox(width: AppSpace.space2),
                    _PhotoPlaceholder(),
                    const SizedBox(width: AppSpace.space2),
                    // Add placeholder
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: context.c.bgRaised,
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(
                            color: context.c.line,
                            style: BorderStyle.solid),
                      ),
                      child: Center(
                        child: Icon(Icons.add,
                            size: 24, color: context.c.inkMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.space4),

                // Language segment
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  padding: const EdgeInsets.all(AppSpace.space1),
                  child: Row(
                    children: langs.asMap().entries.map((e) {
                      final isOn = _langIdx == e.key;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _langIdx = e.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSpace.space2),
                            decoration: BoxDecoration(
                              color: isOn
                                  ? context.c.bgBase
                                  : context.c.bgRaised,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radiusSm),
                              border: isOn
                                  ? Border.all(color: context.c.line)
                                  : null,
                            ),
                            child: Center(
                              child: Text(e.value,
                                  style: AppText.caption.copyWith(
                                    color: isOn
                                        ? context.c.ink
                                        : context.c.inkMuted,
                                  )),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Name field
                Text(context.l10n.productFormNameLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.accent),
                  ),
                  child: TextField(
                    controller: _nameCtrl,
                    style: AppText.bodyMd.copyWith(color: context.c.ink),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.space4,
                          vertical: AppSpace.space3),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Description field
                Text(context.l10n.productFormDescriptionLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  style: AppText.bodyMd.copyWith(color: context.c.ink),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.accent, width: 2),
                    ),
                    filled: true,
                    fillColor: context.c.bgRaised,
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Category field
                Text(context.l10n.productFormCategoryLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space4, vertical: AppSpace.space3),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(_category,
                            style:
                                AppText.bodyMd.copyWith(color: context.c.ink)),
                      ),
                      Icon(Icons.chevron_right,
                          size: 18, color: context.c.inkMuted),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Price field
                Text(context.l10n.productFormPriceLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space4, vertical: AppSpace.space3),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: TextField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    style: AppText.amountMd.copyWith(color: context.c.ink),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Availability toggle
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.productFormAvailableToggle,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink)),
                            Text(
                                context.l10n.productFormAvailableHint,
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted)),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isAvailable,
                        onChanged: (v) => setState(() => _isAvailable = v),
                        activeColor: context.c.accent,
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
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : () => context.popOrGo('/admin/products'),
                    child: Text(context.l10n.save),
                  ),
                ),
                if (widget.productId != null) ...[
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.delete_outline,
                          size: 16, color: context.c.error),
                      label: Text(context.l10n.productFormDeleteButton,
                          style:
                              AppText.bodySm.copyWith(color: context.c.error)),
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

class _PhotoPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(color: context.c.line),
      ),
      child: Center(
        child: Icon(Icons.inventory_2_outlined,
            size: 16, color: context.c.inkMuted),
      ),
    );
  }
}
