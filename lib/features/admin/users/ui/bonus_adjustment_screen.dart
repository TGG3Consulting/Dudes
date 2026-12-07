import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/back_navigation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../core/services/push_notification_sender.dart';
import '../../domain/admin_provider.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../../core/locale/l10n_extension.dart';

class BonusAdjustmentScreen extends ConsumerStatefulWidget {
  final String clientId;
  const BonusAdjustmentScreen({super.key, required this.clientId});

  @override
  ConsumerState<BonusAdjustmentScreen> createState() =>
      _BonusAdjustmentScreenState();
}

class _BonusAdjustmentScreenState
    extends ConsumerState<BonusAdjustmentScreen> {
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  bool _isAdd = true;
  bool _loading = false;
  String? _error;

  static const _quickAmounts = [100, 300, 500, 1000];

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amountStr = _amountCtrl.text.trim();
    final amount = double.tryParse(amountStr);
    if (amount == null || amount <= 0) {
      setState(() => _error = context.l10n.invalidAmountError);
      return;
    }
    final reason = _reasonCtrl.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = context.l10n.emptyReasonError);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final db = Supabase.instance.client;
      final actualAmount = _isAdd ? amount : -amount;

      await db.from('bonus_transactions').insert({
        'user_id': widget.clientId,
        'amount': actualAmount,
        'type': 'admin_adjustment',
        'description': reason,
      });

      final clientData = await db
          .from('profiles')
          .select('bonus_balance')
          .eq('id', widget.clientId)
          .single();

      final current =
          (clientData['bonus_balance'] as num?)?.toDouble() ?? 0.0;
      final newBalance =
          (current + actualAmount).clamp(0, double.infinity);

      await db
          .from('profiles')
          .update({'bonus_balance': newBalance}).eq('id', widget.clientId);

      await PushNotificationSender.send(
        userId: widget.clientId,
        title: _isAdd ? context.l10n.bonusesAccruedPushTitle : context.l10n.bonusesDeductedPushTitle,
        body: _isAdd
            ? context.l10n.bonusesAccruedPushBody(amount.toInt(), reason)
            : context.l10n.bonusesDeductedPushBody(amount.toInt(), reason),
        type: 'bonus',
        data: {'route': '/bonuses'},
      );

      if (mounted) {
        ref.invalidate(adminClientProvider(widget.clientId));
        ref.invalidate(adminClientTransactionsProvider(widget.clientId));
        context.popOrGo('/admin/clients/${widget.clientId}');
      }
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.errorWithDetails('$e'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientAsync = ref.watch(adminClientProvider(widget.clientId));
    final client = clientAsync.valueOrNull;
    final balance = client?.bonusBalance ?? 0;
    final inputAmount =
        double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final newBalance = _isAdd
        ? balance + inputAmount
        : (balance - inputAmount).clamp(0, double.infinity);

    return Scaffold(
      appBar: DudesAppBar(
        leading: IconButton(
          icon: Icon(Icons.close, size: 20, color: context.c.ink),
          onPressed: () => context.popOrGo('/admin/clients/${widget.clientId}'),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.clientBonusesTitle,
              style: AppText.headingSm.copyWith(color: context.c.ink),
            ),
            const SizedBox(width: AppSpace.space2),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space2, vertical: 2),
              decoration: BoxDecoration(
                color: context.c.accentWash,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                border: Border.all(color: context.c.accent),
              ),
              child: Text(
                context.l10n.adminBadgeLabel,
                style: AppText.caption.copyWith(color: context.c.accent),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.space5,
                vertical: AppSpace.space4,
              ),
              children: [
                // Client info row
                if (client != null)
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: context.c.accentWash,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            client.displayName.substring(0, 1).toUpperCase(),
                            style: AppText.bodySm
                                .copyWith(color: context.c.accent),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              client.displayName,
                              style: AppText.bodySm.copyWith(
                                  color: context.c.ink,
                                  fontWeight: FontWeight.w600),
                            ),
                            Text(
                              context.l10n.clientBalanceLabel(balance.toInt()),
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpace.space4),

                // Segment: add / deduct
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  padding: const EdgeInsets.all(AppSpace.space1),
                  child: Row(
                    children: [
                      _SegBtn(
                        label: context.l10n.accrueSegment,
                        icon: Icons.add,
                        selected: _isAdd,
                        onTap: () => setState(() => _isAdd = true),
                      ),
                      _SegBtn(
                        label: context.l10n.deductSegment,
                        icon: Icons.remove,
                        selected: !_isAdd,
                        onTap: () => setState(() => _isAdd = false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Amount field
                Text(
                  context.l10n.howManyPointsLabel,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space2),
                Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.accent),
                  ),
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    style: AppText.amountXl.copyWith(color: context.c.ink),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle:
                          AppText.amountXl.copyWith(color: context.c.inkFaint),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space3),

                // Quick chips
                Wrap(
                  spacing: AppSpace.space2,
                  children: _quickAmounts.map((v) {
                    return GestureDetector(
                      onTap: () {
                        _amountCtrl.text = '$v';
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space3, vertical: AppSpace.space2),
                        decoration: BoxDecoration(
                          color: context.c.bgRaised,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusPill),
                          border: Border.all(color: context.c.line),
                        ),
                        child: Text(
                          v >= 1000 ? '${v ~/ 1000} 000' : '$v',
                          style:
                              AppText.bodySm.copyWith(color: context.c.ink),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpace.space5),

                // Reason field
                Text(
                  context.l10n.reasonLabel,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space2),
                TextField(
                  controller: _reasonCtrl,
                  maxLines: 3,
                  style: AppText.bodyMd.copyWith(color: context.c.ink),
                  decoration: InputDecoration(
                    hintText: context.l10n.reasonHint,
                    hintStyle:
                        AppText.bodyMd.copyWith(color: context.c.inkMuted),
                    filled: true,
                    fillColor: context.c.bgRaised,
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
                      borderSide:
                          BorderSide(color: context.c.accent, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space2),
                Text(
                  context.l10n.reasonVisibilityNote,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),

                if (_error != null) ...[
                  const SizedBox(height: AppSpace.space3),
                  Container(
                    padding: const EdgeInsets.all(AppSpace.space3),
                    decoration: BoxDecoration(
                      color: context.c.errorWash,
                      border: Border.all(color: context.c.error),
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                    ),
                    child: Text(
                      _error!,
                      style: AppText.bodySm.copyWith(color: context.c.error),
                    ),
                  ),
                ],

                const SizedBox(height: AppSpace.space4),

                // card--inverse balance preview
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgInverse,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.wasBalanceLabel,
                            style: AppText.caption.copyWith(
                              color: context.c.inkInverse.withValues(alpha: 0.65),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${balance.toInt()}',
                            style: AppText.amountMd
                                .copyWith(color: context.c.inkInverse),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Center(
                          child: Icon(
                            Icons.arrow_forward,
                            color: context.c.inkInverse.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            context.l10n.willBeBalanceLabel,
                            style: AppText.caption.copyWith(
                              color: context.c.inkInverse.withValues(alpha: 0.65),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${newBalance.toInt()}',
                            style: AppText.amountMd
                                .copyWith(color: context.c.inkInverse),
                          ),
                        ],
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
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: Text(context.l10n.applyButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegBtn({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: AppSpace.space2),
          decoration: BoxDecoration(
            color: selected ? context.c.bgBase : context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusSm),
            border: selected ? Border.all(color: context.c.line) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? context.c.ink : context.c.inkMuted,
              ),
              const SizedBox(width: AppSpace.space1),
              Text(
                label,
                style: AppText.caption.copyWith(
                  color: selected ? context.c.ink : context.c.inkMuted,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
