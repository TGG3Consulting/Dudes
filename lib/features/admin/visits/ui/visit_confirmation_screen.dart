import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  String _searchText = '';
  AdminClient? _foundClient;
  int _selectedBookingIdx = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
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

  void _onClientSelected(AdminClient client) {
    setState(() {
      _foundClient = client;
      _selectedBookingIdx = 0;
    });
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

              ],
            ),
          ),
        ],
      ),
    );
  }
}
