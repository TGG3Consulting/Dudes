import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../domain/booking_provider.dart'
    show bookingProviderAccessDenied, cancelBeforeMinutesProvider;
import '../domain/salon_time.dart';
import '../../bonuses/domain/bonus_provider.dart' show bonusPercentProvider;
import '../../../core/locale/l10n_extension.dart';

// Model for Altegio booking record
class AltegioRecord {
  final int id;
  final String? locationId;
  final String? companyId;
  final String? localId;
  final String? address;
  final bool cancelled;
  final String? serviceName;
  final double? servicePrice;
  final String? staffName;
  final DateTime datetime;
  final int attendance; // 0=wait, 1=confirmed, 2=arrived, 3=no-show

  const AltegioRecord({
    required this.id,
    this.locationId,
    this.companyId,
    this.localId,
    this.address,
    this.cancelled = false,
    this.serviceName,
    this.servicePrice,
    this.staffName,
    required this.datetime,
    required this.attendance,
  });

  factory AltegioRecord.fromLocalDb(Map<String, dynamic> b) {
    DateTime dt;
    try {
      dt = parseSalonDateTime(b['datetime'] as String?) ?? DateTime.now();
    } catch (_) {
      dt = DateTime.now();
    }
    return AltegioRecord(
      id: (b['altegio_record_id'] as int?) ?? 0,
      locationId: b['location_id'] as String?,
      companyId: (b['locations'] as Map?)?['altegio_branch_id']?.toString(),
      localId: b['id'] as String?,
      address: (b['locations'] as Map?)?['address'] as String?,
      cancelled: b['status'] == 'cancelled' || b['visit_status'] == 'cancelled',
      serviceName: b['service_name'] as String?,
      servicePrice: (b['price'] as num?)?.toDouble(),
      staffName: b['staff_name'] as String?,
      datetime: dt,
      attendance: switch (b['visit_status']) {
        'completed' => 1,
        'no_show' => -1,
        _ => 2,
      },
    );
  }

  factory AltegioRecord.fromJson(
    Map<String, dynamic> json, {
    AltegioRecord? local,
  }) {
    DateTime dt;
    final dateField =
        json['date'] as String? ?? json['datetime'] as String? ?? '';
    try {
      dt = parseSalonDateTime(dateField) ?? local?.datetime ?? DateTime.now();
    } catch (_) {
      dt = DateTime.now();
    }

    String? svcName;
    double? svcPrice;
    final services = json['services'] as List?;
    if (services != null && services.isNotEmpty) {
      final svc = services.first as Map<String, dynamic>;
      svcName = svc['title'] as String? ?? svc['name'] as String?;
      svcPrice = (svc['cost'] as num?)?.toDouble();
    }

    String? staff;
    final staffMap = json['staff'] as Map<String, dynamic>?;
    if (staffMap != null) {
      staff = staffMap['name'] as String?;
    }

    final att = (json['visit_attendance'] ?? json['attendance']) as int? ?? 0;

    return AltegioRecord(
      id: json['id'] as int? ?? 0,
      locationId: local?.locationId,
      companyId: local?.companyId ?? json['company_id']?.toString(),
      localId: local?.localId,
      address: local?.address,
      cancelled: local?.cancelled == true || json['deleted'] == true,
      serviceName: svcName,
      servicePrice: svcPrice,
      staffName: staff,
      datetime: dt,
      attendance: att,
    );
  }

  String get initials {
    final name = staffName ?? '';
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  bool get canCancel =>
      id > 0 && localId != null && companyId != null && !cancelled;

  Map<String, Object?> get rescheduleArguments => {
        'rescheduleRecordId': id,
        'rescheduleLocationId': locationId,
      };
}

Future<void> cancelOwnBooking(AltegioRecord record) async {
  final client = Supabase.instance.client;
  final userId = client.auth.currentUser?.id;
  final companyId = record.companyId;
  if (userId == null ||
      companyId == null ||
      !record.canCancel ||
      record.id <= 0) {
    throw StateError('Missing booking ownership or branch');
  }
  final response = await client.functions.invoke(
    'altegio-cancel',
    body: {
      'location_id': record.locationId,
      'company_id': companyId,
      'record_id': record.id
    },
  );
  if (response.status != 200 || (response.data as Map?)?['success'] != true) {
    throw StateError('Altegio did not confirm cancellation');
  }
}

final myBookingsProvider =
    FutureProvider.autoDispose<List<AltegioRecord>>((ref) async {
  final client = Supabase.instance.client;
  final userId = client.auth.currentUser?.id;
  if (userId == null) return [];
  final rows = await client
      .from('bookings')
      .select(
          'id,location_id,altegio_record_id,service_name,staff_name,price,datetime,status,visit_status,locations(altegio_branch_id,address)')
      .eq('user_id', userId)
      .not('altegio_record_id', 'is', null);
  final localRecords = {
    for (final record in rows.map(AltegioRecord.fromLocalDb))
      if (record.id > 0) record.id: record,
  };
  List<dynamic> remoteRecords = [];
  try {
    final result = await client.functions.invoke('altegio-records');
    final body = result.data as Map<String, dynamic>?;
    remoteRecords = body?['data'] as List? ?? [];
    if (body == null || (body['error'] != null && remoteRecords.isEmpty)) {
      throw const FormatException('Booking history unavailable');
    }
  } on Exception {
    if (localRecords.isEmpty) rethrow;
  }
  final records = Map<int, AltegioRecord>.of(localRecords);
  for (final entry in remoteRecords.whereType<Map<String, dynamic>>()) {
    final id = entry['id'];
    if (id is! int || id <= 0) continue;
    records[id] = AltegioRecord.fromJson(entry, local: localRecords[id]);
  }
  return records.values.where((record) => !record.cancelled).toList()
    ..sort((a, b) => b.datetime.compareTo(a.datetime));
});

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  int _tab = 0; // 0=upcoming, 1=history

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    final cancelBeforeMinutes = ref.watch(cancelBeforeMinutesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgRaised = context.c.bgRaised;
    final line = context.c.line;
    final lineStrong = context.c.lineStrong;
    final now = DateTime.now();

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: context.l10n.myBookingsTitle,
      ),
      body: bookingsAsync.when(
        loading: () => const Center(child: SizedBox.shrink()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.space5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 48, color: inkMuted),
                const SizedBox(height: AppSpace.space3),
                Text(context.l10n.errorLoadBookings,
                    style: AppText.bodyMd.copyWith(color: ink)),
                const SizedBox(height: AppSpace.space2),
                ElevatedButton(
                  onPressed: () => ref.refresh(myBookingsProvider),
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          ),
        ),
        data: (bookings) {
          final upcoming =
              bookings.where((b) => b.datetime.isAfter(now)).toList();
          final history =
              bookings.where((b) => !b.datetime.isAfter(now)).toList();

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(myBookingsProvider),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.space5, AppSpace.space3, AppSpace.space5, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Segmented control
                        Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: bgRaised,
                            border: Border.all(color: line),
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusPill),
                          ),
                          child: Row(
                            children: [
                              _SegItem(
                                label: context.l10n.tabUpcoming,
                                isActive: _tab == 0,
                                onTap: () => setState(() => _tab = 0),
                                isDark: isDark,
                              ),
                              _SegItem(
                                label: context.l10n.tabHistory,
                                isActive: _tab == 1,
                                onTap: () => setState(() => _tab = 1),
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpace.space4),
                      ],
                    ),
                  ),
                ),
                if (_tab == 0) ...[
                  if (upcoming.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyBookings(
                        isDark: isDark,
                        ink: ink,
                        inkMuted: inkMuted,
                        bgRaised: bgRaised,
                        line: line,
                      ),
                    )
                  else ...[
                    // Group by date
                    ..._buildUpcomingSliver(upcoming, isDark, ink, inkMuted,
                        bgRaised, line, lineStrong, now, cancelBeforeMinutes),
                    // New booking CTA
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpace.space5, AppSpace.space4, AppSpace.space5, 0),
                      sliver: SliverToBoxAdapter(
                        child: _NewBookingCard(
                            isDark: isDark,
                            ink: ink,
                            inkMuted: inkMuted,
                            line: line),
                      ),
                    ),
                  ],
                ] else ...[
                  if (history.isEmpty)
                    const SliverFillRemaining(
                        hasScrollBody: false, child: SizedBox())
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpace.space5, 0, AppSpace.space5, AppSpace.space8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => _HistoryItem(
                              record: history[i],
                              isDark: isDark,
                              ink: ink,
                              inkMuted: inkMuted,
                              line: line),
                          childCount: history.length,
                        ),
                      ),
                    ),
                ],
                const SliverPadding(
                    padding: EdgeInsets.only(bottom: AppSpace.space8)),
              ],
            ),
          );
        },
      ),
    );
  }

  List<SliverWidget> _buildUpcomingSliver(
    List<AltegioRecord> upcoming,
    bool isDark,
    Color ink,
    Color inkMuted,
    Color bgRaised,
    Color line,
    Color lineStrong,
    DateTime now,
    int cancelBeforeMinutes,
  ) {
    // Group by "tomorrow" / date string
    final Map<String, List<AltegioRecord>> grouped = {};
    final salonNow = salonWallTime(now);
    final tomorrow =
        DateTime.utc(salonNow.year, salonNow.month, salonNow.day + 1);

    for (final b in upcoming) {
      final d = salonWallTime(b.datetime);
      String key;
      if (d.year == tomorrow.year &&
          d.month == tomorrow.month &&
          d.day == tomorrow.day) {
        key = context.l10n.groupLabelTomorrow;
      } else {
        final lang = Localizations.localeOf(context).languageCode;
        key = DateFormat('d MMMM', lang).format(d);
      }
      grouped.putIfAbsent(key, () => []).add(b);
    }

    return grouped.entries.map((entry) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(
            AppSpace.space5, 0, AppSpace.space5, AppSpace.space3),
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.space2),
                child: Text(
                  entry.key.toUpperCase(),
                  style: AppText.caption.copyWith(color: inkMuted),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.space3),
                    child: _UpcomingCard(
                        record: entry.value[i],
                        cancelBeforeMinutes: cancelBeforeMinutes),
                  );
                },
                childCount: entry.value.length,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

typedef SliverWidget = Widget;

class _SegItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDark;

  _SegItem({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final inkMuted = context.c.inkMuted;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? context.c.accent : null,
            borderRadius: BorderRadius.circular(AppRadius.radiusPill),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppText.bodySm.copyWith(
              color: isActive ? context.c.onAccent : inkMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _UpcomingCard extends ConsumerStatefulWidget {
  final AltegioRecord record;
  final int cancelBeforeMinutes;

  const _UpcomingCard({
    required this.record,
    required this.cancelBeforeMinutes,
  });

  @override
  ConsumerState<_UpcomingCard> createState() => _UpcomingCardState();
}

class _UpcomingCardState extends ConsumerState<_UpcomingCard> {
  bool _cancelling = false;

  bool get _canModify => widget.record.datetime.isAfter(
        DateTime.now().add(Duration(minutes: widget.cancelBeforeMinutes)),
      );

  String get _timeStr {
    final dt = salonWallTime(widget.record.datetime);
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.cancelBookingDialogTitle),
        content: Text(context.l10n.cancelBookingDialogBody(_timeStr)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancelDialogButtonBack),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: ctx.c.error),
            child: Text(context.l10n.cancelDialogButtonConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    try {
      await cancelOwnBooking(widget.record);
      if (!mounted) return;
      ref.invalidate(myBookingsProvider);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
            error is FunctionException &&
                    bookingProviderAccessDenied(error.details)
                ? context.l10n.bookingProviderAccessUnavailable
                : context.l10n.snackbarCancelFailed,
          )),
        );
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final accentWash = context.c.accentWash;
    final accentLine = context.c.accent;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canModify = _canModify;

    return Container(
      padding: const EdgeInsets.all(AppSpace.space4),
      decoration: BoxDecoration(
        color: accentWash,
        border: Border.all(color: accentLine),
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_timeStr,
                        style: AppText.amountMd.copyWith(color: ink)),
                    const SizedBox(height: 4),
                    Text(widget.record.serviceName ?? '—',
                        style: AppText.bodyMd
                            .copyWith(color: ink, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      [
                        widget.record.staffName,
                        if (widget.record.servicePrice != null)
                          '${widget.record.servicePrice!.toInt()} ֏'
                      ].whereType<String>().join(' · '),
                      style: AppText.bodySm.copyWith(color: inkMuted),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _StatusBadge(record: widget.record, isDark: isDark),
                  const SizedBox(height: AppSpace.space2),
                  _AvatarBadge(
                      initials: widget.record.initials, isDark: isDark),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.space4),
          if (canModify)
            Row(
              children: [
                if (widget.record.canCancel && widget.record.locationId != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _cancelling
                          ? null
                          : () => context.push(
                                '/booking',
                                extra: widget.record.rescheduleArguments,
                              ),
                      child: Text(context.l10n.buttonReschedule),
                    ),
                  ),
                Expanded(
                  child: _cancelling
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : TextButton(
                          onPressed: widget.record.canCancel ? _cancel : null,
                          child: Text(
                            context.l10n.buttonCancel,
                            style:
                                AppText.bodySm.copyWith(color: context.c.error),
                          ),
                        ),
                ),
              ],
            )
          else
            Text(
              context.l10n
                  .modifyUnavailableHint(widget.cancelBeforeMinutes ~/ 60),
              style: AppText.caption.copyWith(color: inkMuted),
            ),
        ],
      ),
    );
  }
}

class _HistoryItem extends ConsumerWidget {
  final AltegioRecord record;
  final bool isDark;
  final Color ink;
  final Color inkMuted;
  final Color line;

  const _HistoryItem({
    required this.record,
    required this.isDark,
    required this.ink,
    required this.inkMuted,
    required this.line,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bonusFraction = ref.watch(bonusPercentProvider);
    final dt = salonWallTime(record.datetime);
    final dateStr =
        '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')} · '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} · '
        '${record.staffName ?? '—'}';

    final isNoShow = record.attendance == -1;
    final isCame = record.attendance == 1 || record.attendance == 2;
    final bonus = record.servicePrice != null
        ? '+${(record.servicePrice! * bonusFraction).round()}'
        : '';

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpace.space3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.c.bgOverlay,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              record.initials,
              style: AppText.bodySm.copyWith(
                color: isNoShow ? inkMuted.withValues(alpha: 0.55) : inkMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.serviceName ?? '—',
                  style: AppText.bodyMd.copyWith(
                    color: isNoShow ? inkMuted.withValues(alpha: 0.55) : ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  style: AppText.tabular.copyWith(
                    color:
                        isNoShow ? inkMuted.withValues(alpha: 0.45) : inkMuted,
                    decoration: isNoShow ? TextDecoration.lineThrough : null,
                  ),
                ),
                SizedBox(height: 4),
                if (isCame)
                  Row(
                    children: [
                      Icon(Icons.check, size: 14, color: context.c.success),
                      SizedBox(width: 4),
                      Text(
                        context.l10n.visitConfirmedWithBonus(bonus),
                        style: AppText.bodySm.copyWith(
                            color: context.c.success,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  )
                else if (isNoShow)
                  Row(
                    children: [
                      Icon(Icons.close, size: 14, color: context.c.error),
                      SizedBox(width: 4),
                      Text(
                        context.l10n.noShowNoBonuses,
                        style: AppText.bodySm.copyWith(color: context.c.error),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBookings extends StatelessWidget {
  final bool isDark;
  final Color ink;
  final Color inkMuted;
  final Color bgRaised;
  final Color line;

  const _EmptyBookings({
    required this.isDark,
    required this.ink,
    required this.inkMuted,
    required this.bgRaised,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpace.space5, AppSpace.space8, AppSpace.space5, AppSpace.space8),
      child: Column(
        children: [
          Icon(Icons.calendar_today_outlined, size: 48, color: inkMuted),
          const SizedBox(height: AppSpace.space4),
          Text(
            context.l10n.emptyBookingsLabel,
            style: AppText.bodyMd
                .copyWith(color: inkMuted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpace.space6),
          _NewBookingCard(
              isDark: isDark, ink: ink, inkMuted: inkMuted, line: line),
        ],
      ),
    );
  }
}

class _NewBookingCard extends StatelessWidget {
  final bool isDark;
  final Color ink;
  final Color inkMuted;
  final Color line;

  const _NewBookingCard({
    required this.isDark,
    required this.ink,
    required this.inkMuted,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/booking'),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.space4),
        decoration: BoxDecoration(
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: line),
                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              ),
              child: Icon(Icons.add, size: 20, color: inkMuted),
            ),
            const SizedBox(width: AppSpace.space3),
            Expanded(
              child: Text(
                context.l10n.newBookingCard,
                style: AppText.bodyMd
                    .copyWith(color: ink, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.chevron_right, color: inkMuted),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final AltegioRecord record;
  final bool isDark;

  const _StatusBadge({required this.record, required this.isDark});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (record.attendance) {
      case 2:
        bg = context.c.accent.withValues(alpha: 0.15);
        fg = context.c.accent;
        label = context.l10n.statusConfirmed;
        break;
      case 1:
        bg = context.c.success.withValues(alpha: 0.15);
        fg = context.c.success;
        label = context.l10n.statusCame;
        break;
      case -1:
        bg = context.c.error.withValues(alpha: 0.15);
        fg = context.c.error;
        label = context.l10n.statusNoShow;
        break;
      default:
        bg = (context.c.bgOverlay);
        fg = context.c.inkMuted;
        label = context.l10n.statusWaiting;
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpace.space2, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  final String initials;
  final bool isDark;

  _AvatarBadge({required this.initials, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: context.c.accent,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppText.caption
            .copyWith(color: context.c.onAccent, fontWeight: FontWeight.w700),
      ),
    );
  }
}
