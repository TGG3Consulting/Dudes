import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../domain/admin_models.dart';
import '../../domain/admin_provider.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../bonuses/domain/bonus_provider.dart' show loyaltyTiersProvider;

class VisitConfirmationScreen extends ConsumerStatefulWidget {
  const VisitConfirmationScreen({super.key});

  @override
  ConsumerState<VisitConfirmationScreen> createState() =>
      _VisitConfirmationScreenState();
}

class _VisitConfirmationScreenState
    extends ConsumerState<VisitConfirmationScreen> {
  final _searchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController(text: '0');
  String _searchText = '';
  AdminClient? _foundClient;
  int _selectedBookingIdx = 0;
  bool _deductBonuses = false;
  int _bonusDeduct = 0;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  String _initials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _tierNameForVisits(BuildContext context, int visits, List<LoyaltyTier> tiers) {
    if (tiers.isEmpty) {
      if (visits >= 15) return context.l10n.tierVip;
      if (visits >= 8) return context.l10n.tierHandsome;
      if (visits >= 3) return context.l10n.tierRegular;
      return context.l10n.tierNewcomer;
    }
    final sorted = List<LoyaltyTier>.from(tiers)
      ..sort((a, b) => b.minVisits.compareTo(a.minVisits));
    for (final t in sorted) {
      if (visits >= t.minVisits) return t.name;
    }
    return tiers.last.name;
  }

  double _bonusPercentForVisits(int visits, List<LoyaltyTier> tiers) {
    if (tiers.isEmpty) return 3.0;
    final sorted = List<LoyaltyTier>.from(tiers)
      ..sort((a, b) => b.minVisits.compareTo(a.minVisits));
    for (final t in sorted) {
      if (visits >= t.minVisits) return t.bonusPercent;
    }
    return tiers.last.bonusPercent;
  }

  int get _cashToPay {
    final amount = int.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (!_deductBonuses) return amount;
    return (amount - _bonusDeduct).clamp(0, amount);
  }

  void _onClientSelected(AdminClient client) {
    setState(() {
      _foundClient = client;
      _selectedBookingIdx = 0;
      _bonusDeduct = client.bonusBalance.toInt().clamp(0, 3000);
      _deductBonuses = client.bonusBalance > 0;
    });
  }

  Future<void> _confirm() async {
    final client = _foundClient;
    if (client == null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final bookings =
          ref.read(adminClientBookingsProvider(client.id)).valueOrNull ?? [];
      final selectedBooking =
          bookings.isNotEmpty && _selectedBookingIdx < bookings.length
              ? bookings[_selectedBookingIdx]
              : null;

      final desc =
          selectedBooking?.serviceName ?? context.l10n.defaultVisitDescription;

      final tiers = await ref.read(loyaltyTiersProvider.future);
      final bonusPct = _bonusPercentForVisits(client.visitCount, tiers);
      final amount = int.tryParse(_amountCtrl.text.trim()) ?? 0;
      final bonusEarned = (amount * bonusPct / 100).round();

      final result = await Supabase.instance.client.rpc('confirm_visit',
          params: {
            'p_user_id': client.id,
            'p_description': desc,
            'p_earn_amount': bonusEarned,
            'p_deduct_amount': _deductBonuses ? _bonusDeduct : 0,
          });

      if (result is Map && result['error'] != null) {
        throw Exception(result['error']);
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _noShow() {
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(adminClientsProvider);
    final tiersAsync = ref.watch(loyaltyTiersProvider);
    final tiers = tiersAsync.valueOrNull ?? [];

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

    final clients = clientsAsync.valueOrNull ?? [];
    final matches = _searchText.length >= 2
        ? clients
            .where((c) =>
                (c.fullName?.toLowerCase().contains(_searchText.toLowerCase()) ??
                    false) ||
                (c.phone?.contains(_searchText) ?? false))
            .take(1)
            .toList()
        : <AdminClient>[];
    final shown = matches.isNotEmpty ? matches.first : _foundClient;

    final bookingsAsync = _foundClient != null
        ? ref.watch(adminClientBookingsProvider(_foundClient!.id))
        : null;
    final bookings = bookingsAsync?.valueOrNull ?? [];

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.visitTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
        actions: const [ThemeToggleButton()],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space5, vertical: AppSpace.space4),
              children: [
                // Search bar
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    style: AppText.bodyMd.copyWith(color: context.c.ink),
                    decoration: InputDecoration(
                      hintText: context.l10n.firstNameHintExample,
                      hintStyle:
                          AppText.bodyMd.copyWith(color: context.c.inkMuted),
                      prefixIcon: Icon(Icons.search,
                          size: 20, color: context.c.inkMuted),
                      suffixIcon: _searchText.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close,
                                  size: 18, color: context.c.inkMuted),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _searchText = '';
                                  _foundClient = null;
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.space4,
                          vertical: AppSpace.space3),
                    ),
                    onChanged: (v) => setState(() => _searchText = v),
                  ),
                ),

                // Found client card
                if (shown != null) ...[
                  const SizedBox(height: AppSpace.space3),
                  GestureDetector(
                    onTap: () => _onClientSelected(shown),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpace.space4),
                      decoration: BoxDecoration(
                        color: context.c.bgRaised,
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(color: context.c.line),
                      ),
                      child: Row(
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
                                _initials(shown.displayName),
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
                                Text(shown.displayName,
                                    style: AppText.bodySm
                                        .copyWith(color: context.c.ink)),
                                Text(
                                  [
                                    if (shown.phone != null) shown.phone!,
                                    _tierNameForVisits(
                                        context, shown.visitCount, tiers),
                                    '${shown.bonusBalance.toInt()} ֏',
                                  ].join(' · '),
                                  style: AppText.caption
                                      .copyWith(color: context.c.inkMuted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right,
                              size: 16, color: context.c.inkMuted),
                        ],
                      ),
                    ),
                  ),
                ],

                // "Записи на сегодня"
                const SizedBox(height: AppSpace.space2),
                Text(context.l10n.todayBookingsLabel,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),

                // Bookings loading / empty
                if (_foundClient != null) ...[
                  if (bookingsAsync != null && bookingsAsync.isLoading)
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpace.space3),
                      child: Text(context.l10n.loading,
                          style: AppText.bodySm
                              .copyWith(color: context.c.inkMuted)),
                    )
                  else if (bookings.isEmpty)
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpace.space3),
                      child: Text(
                        context.l10n.noBookingsToday,
                        style: AppText.bodySm
                            .copyWith(color: context.c.inkMuted),
                      ),
                    ),
                ],

                // Booking cards
                ...bookings.asMap().entries.map((e) {
                  final i = e.key;
                  final b = e.value;
                  final isSelected = _selectedBookingIdx == i;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.space3),
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedBookingIdx = i;
                        _amountCtrl.text = b.price.toInt().toString();
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpace.space4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? context.c.accentWash
                              : context.c.bgRaised,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusMd),
                          border: Border.all(
                            color: isSelected
                                ? context.c.accent
                                : context.c.line,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 56,
                              child: Text(
                                b.timeLabel,
                                style: AppText.amountMd.copyWith(
                                  color: isSelected
                                      ? context.c.accent
                                      : context.c.inkMuted,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(b.serviceName ?? '—',
                                      style: AppText.bodySm
                                          .copyWith(color: context.c.ink)),
                                  Text(
                                    context.l10n.staffAndDurationFormat(b.staffName ?? '—', b.durationMinutes),
                                    style: AppText.caption.copyWith(
                                        color: context.c.inkMuted),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? context.c.accent
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? null
                                    : Border.all(color: context.c.line),
                              ),
                              child: isSelected
                                  ? Icon(Icons.check,
                                      size: 14, color: context.c.onAccent)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                // Amount field
                const SizedBox(height: AppSpace.space2),
                Text('${context.l10n.visitAmountLabel} ${context.l10n.visitAmountFromAltegio}',
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.accent),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _amountCtrl,
                          keyboardType: TextInputType.number,
                          style:
                              AppText.amountMd.copyWith(color: context.c.ink),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: AppSpace.space4,
                                vertical: AppSpace.space3),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.only(right: AppSpace.space4),
                        child: Text('֏',
                            style: AppText.amountMd
                                .copyWith(color: context.c.inkMuted)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Bonus card
                if (_foundClient != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpace.space4),
                    decoration: BoxDecoration(
                      color: context.c.bgRaised,
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      border: Border.all(color: context.c.line),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.l10n.deductBonusesLabel,
                                      style: AppText.bodySm
                                          .copyWith(color: context.c.ink)),
                                  Text(
                                    context.l10n.availableBonusesForDeduction(_foundClient!.bonusBalance.toInt(), _bonusDeduct),
                                    style: AppText.caption
                                        .copyWith(color: context.c.inkMuted),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _deductBonuses,
                              onChanged: (v) =>
                                  setState(() => _deductBonuses = v),
                              activeColor: context.c.accent,
                            ),
                          ],
                        ),
                        if (_deductBonuses) ...[
                          const SizedBox(height: AppSpace.space4),
                          Container(height: 1, color: context.c.line),
                          const SizedBox(height: AppSpace.space4),
                          Row(
                            children: [
                              _Stepper(
                                value: _bonusDeduct,
                                onDecrement: () => setState(() {
                                  _bonusDeduct = (_bonusDeduct - 100)
                                      .clamp(0, _foundClient!.bonusBalance.toInt());
                                }),
                                onIncrement: () => setState(() {
                                  _bonusDeduct = (_bonusDeduct + 100)
                                      .clamp(0, _foundClient!.bonusBalance.toInt());
                                }),
                              ),
                              const Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(context.l10n.cashToPayLabel,
                                      style: AppText.caption
                                          .copyWith(color: context.c.inkMuted)),
                                  Text('$_cashToPay ֏',
                                      style: AppText.amountMd
                                          .copyWith(color: context.c.ink)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                if (_error != null) ...[
                  const SizedBox(height: AppSpace.space3),
                  Container(
                    padding: const EdgeInsets.all(AppSpace.space3),
                    decoration: BoxDecoration(
                      color: context.c.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    ),
                    child: Text(_error!,
                        style: AppText.bodySm
                            .copyWith(color: context.c.error)),
                  ),
                ],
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
                    onPressed:
                        _loading || _foundClient == null ? null : _confirm,
                    child: Text(context.l10n.confirmVisitButton),
                  ),
                ),
                const SizedBox(height: AppSpace.space2),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _loading ? null : _noShow,
                    child: Text(context.l10n.clientNoShowButton,
                        style: AppText.bodySm
                            .copyWith(color: context.c.inkMuted)),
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

class _Stepper extends StatelessWidget {
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _Stepper({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.space1),
      decoration: BoxDecoration(
        color: context.c.bgBase,
        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        border: Border.all(color: context.c.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrement,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: context.c.bgRaised,
                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              ),
              child: Center(
                child: Text('−',
                    style: AppText.bodyMd.copyWith(color: context.c.ink)),
              ),
            ),
          ),
          SizedBox(
            width: 64,
            child: Center(
              child: Text('$value',
                  style: AppText.bodyMd.copyWith(color: context.c.ink)),
            ),
          ),
          GestureDetector(
            onTap: onIncrement,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: context.c.bgRaised,
                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              ),
              child: Center(
                child: Text('+',
                    style: AppText.bodyMd.copyWith(color: context.c.ink)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
