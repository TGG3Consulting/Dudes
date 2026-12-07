import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/back_navigation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../bonuses/domain/bonus_provider.dart';

class LoyaltyTierFormScreen extends ConsumerStatefulWidget {
  final String? tierId;
  const LoyaltyTierFormScreen({super.key, this.tierId});

  @override
  ConsumerState<LoyaltyTierFormScreen> createState() =>
      _LoyaltyTierFormScreenState();
}

class _LoyaltyTierFormScreenState
    extends ConsumerState<LoyaltyTierFormScreen> {
  final _nameHyCtrl = TextEditingController();
  final _nameRuCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _thresholdCtrl = TextEditingController();
  int _percent = 10;
  bool _isActive = true;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameHyCtrl.dispose();
    _nameRuCtrl.dispose();
    _nameEnCtrl.dispose();
    _thresholdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tiersAsync = ref.watch(loyaltyTiersProvider);
    final existingTier = tiersAsync.valueOrNull
        ?.where((t) => t.id == widget.tierId)
        .firstOrNull;

    if (existingTier != null && !_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _nameHyCtrl.text = existingTier.nameHy;
        _nameRuCtrl.text = existingTier.nameRu.isNotEmpty ? existingTier.nameRu : existingTier.name;
        _nameEnCtrl.text = existingTier.nameEn;
        _thresholdCtrl.text = '${existingTier.minVisits}';
        setState(() {
          _percent = existingTier.bonusPercent.round();
        });
      });
    } else if (widget.tierId == null && !_initialized) {
      _initialized = true;
    }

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
        leading: const DudesBackButton(fallbackLocation: '/admin/loyalty'),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.loyaltyTierFormTitle,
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
                Text(context.l10n.tierNameThreeLanguagesLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space3),

                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _LangField(
                          label: context.l10n.langNameHy, controller: _nameHyCtrl),
                      Container(height: 1, color: context.c.line),
                      _LangField(
                          label: context.l10n.tierNameRussianLabel, controller: _nameRuCtrl),
                      Container(height: 1, color: context.c.line),
                      _LangField(
                          label: context.l10n.langNameEn, controller: _nameEnCtrl, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                Text(context.l10n.tierMonthlyThresholdLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: TextField(
                    controller: _thresholdCtrl,
                    keyboardType: TextInputType.number,
                    style: AppText.amountMd.copyWith(color: context.c.ink),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.space4,
                          vertical: AppSpace.space3),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space2),
                Text(context.l10n.tierThresholdHint,
                    style: AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space4),

                Text(context.l10n.tierBonusPercentLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space3),

                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => setState(
                            () => _percent = (_percent - 1).clamp(1, 50)),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.c.bgBase,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusSm),
                            border: Border.all(color: context.c.line),
                          ),
                          child: Icon(Icons.remove,
                              size: 20, color: context.c.ink),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Center(
                          child: Text('$_percent%',
                              style: AppText.amountMd
                                  .copyWith(color: context.c.ink)),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(
                            () => _percent = (_percent + 1).clamp(1, 50)),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.c.bgBase,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusSm),
                            border: Border.all(color: context.c.line),
                          ),
                          child: Icon(Icons.add,
                              size: 20, color: context.c.ink),
                        ),
                      ),
                    ],
                  ),
                ),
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
                        child: RichText(
                          text: TextSpan(
                            style: AppText.caption
                                .copyWith(color: context.c.inkMuted),
                            children: [
                              TextSpan(text: context.l10n.tierBonusPreviewPrefix),
                              TextSpan(
                                text: '+${(6000 * _percent / 100).round()}',
                                style: AppText.caption
                                    .copyWith(color: context.c.accent),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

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
                            Text(context.l10n.tierActiveLabel,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink)),
                            Text(context.l10n.tierClientsCountHint(187),
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted)),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        activeColor: context.c.accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space3),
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
                      Icon(Icons.info_outline,
                          size: 20, color: context.c.inkMuted),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Text(
                          context.l10n.tierPercentChangeNote,
                          style: AppText.caption
                              .copyWith(color: context.c.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
                    onPressed: _saving ? null : () async {
                      final nameRu = _nameRuCtrl.text.trim();
                      if (nameRu.isEmpty) return;
                      setState(() => _saving = true);
                      try {
                        final minVisits = int.tryParse(
                          _thresholdCtrl.text.replaceAll(RegExp(r'\D'), ''),
                        ) ?? 0;
                        final data = {
                          'name': nameRu,
                          'name_ru': nameRu,
                          'name_hy': _nameHyCtrl.text.trim(),
                          'name_en': _nameEnCtrl.text.trim(),
                          'min_visits': minVisits,
                          'bonus_percent': _percent,
                        };
                        if (widget.tierId == null) {
                          await Supabase.instance.client
                              .from('loyalty_tiers')
                              .insert(data);
                        } else {
                          await Supabase.instance.client
                              .from('loyalty_tiers')
                              .update(data)
                              .eq('id', widget.tierId!);
                        }
                        ref.invalidate(loyaltyTiersProvider);
                        if (context.mounted) context.popOrGo('/admin/loyalty');
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.l10n.errorWithDetails('$e'))),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _saving = false);
                      }
                    },
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(context.l10n.saveTierButton),
                  ),
                ),
                if (widget.tierId != null) ...[
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.delete_outline,
                          size: 16, color: context.c.error),
                      label: Text(context.l10n.deleteTierButton,
                          style: AppText.bodySm
                              .copyWith(color: context.c.error)),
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

class _LangField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isLast;

  const _LangField({
    required this.label,
    required this.controller,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space2),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(label,
                style:
                    AppText.caption.copyWith(color: context.c.inkMuted)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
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
