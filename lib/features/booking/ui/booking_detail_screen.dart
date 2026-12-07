import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/back_navigation.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/booking_provider.dart'
    show bookingProviderAccessDenied, cancelBeforeMinutesProvider;
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import 'my_bookings_screen.dart';
import '../domain/salon_time.dart';
import '../../../core/locale/l10n_extension.dart';
import '../../../core/locale/locale_provider.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const BookingDetailScreen({super.key, required this.id});

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  bool _showCancelDialog = false;
  bool _cancelling = false;

  Future<void> _cancelRecord(AltegioRecord record) async {
    setState(() {
      _showCancelDialog = false;
      _cancelling = true;
    });
    try {
      await cancelOwnBooking(record);
      if (!mounted) return;
      ref.invalidate(myBookingsProvider);
      context.popOrGo('/my-bookings');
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

  String _formatDatetime(DateTime dt, String lang) {
    return DateFormat('E, d MMMM', lang).format(dt);
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    final lang = ref.watch(localeProvider).languageCode;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final line = context.c.line;

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(fallbackLocation: '/my-bookings'),
        titleText: context.l10n.bookingDetailTitle,
      ),
      body: bookingsAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: context.c.error),
              const SizedBox(height: AppSpace.space3),
              Text(context.l10n.errorLoadBooking,
                  style: AppText.bodyMd.copyWith(color: ink)),
            ],
          ),
        ),
        data: (bookings) {
          AltegioRecord? record;
          try {
            record = bookings.firstWhere((b) => b.id.toString() == widget.id);
          } catch (_) {}

          if (record == null) {
            return Center(
              child: Text(context.l10n.bookingNotFound,
                  style: AppText.bodyMd.copyWith(color: inkMuted)),
            );
          }

          final r = record;
          final canModify = r.canCancel &&
              r.datetime.isAfter(
                DateTime.now().add(
                    Duration(minutes: ref.watch(cancelBeforeMinutesProvider))),
              );
          final salonTime = salonWallTime(r.datetime);
          final dateStr = _formatDatetime(salonTime, lang);
          final timeStr = _formatTime(salonTime);
          final address = r.address;

          return Stack(
            children: [
              SafeArea(
                top: false,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpace.space5,
                          AppSpace.space4,
                          AppSpace.space5,
                          AppSpace.space8,
                        ),
                        children: [
                          // Accent header card
                          Container(
                            padding: const EdgeInsets.all(AppSpace.space4),
                            decoration: BoxDecoration(
                              color: context.c.accentWash,
                              border: Border.all(color: context.c.accent),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radiusMd),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        dateStr,
                                        style: AppText.caption.copyWith(
                                          color: context.c.accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpace.space1),
                                      Text(
                                        timeStr,
                                        style: AppText.headingXl
                                            .copyWith(color: ink),
                                      ),
                                    ],
                                  ),
                                ),
                                _StatusBadge(attendance: r.attendance),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSpace.space4),

                          // Details card (kv rows)
                          Container(
                            decoration: BoxDecoration(
                              color: context.c.bgRaised,
                              border: Border.all(color: line),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radiusMd),
                            ),
                            child: Column(
                              children: [
                                _KvRow(
                                    label: context.l10n.detailLabelService,
                                    value: r.serviceName ?? '—',
                                    line: line,
                                    ink: ink,
                                    inkMuted: inkMuted),
                                _KvRow(
                                    label: context.l10n.detailLabelBarber,
                                    value: r.staffName ?? '—',
                                    line: line,
                                    ink: ink,
                                    inkMuted: inkMuted),
                                _KvRow(
                                    label: context.l10n.detailLabelDuration,
                                    value: context.l10n.detailDurationValue,
                                    line: line,
                                    ink: ink,
                                    inkMuted: inkMuted,
                                    isTabular: true),
                                _KvRow(
                                    label: context.l10n.detailLabelPrice,
                                    value: r.servicePrice != null
                                        ? '${r.servicePrice!.toInt()} ֏'
                                        : '—',
                                    line: line,
                                    ink: ink,
                                    inkMuted: inkMuted,
                                    isAmount: true,
                                    isLast: true),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSpace.space4),

                          if (address != null && address.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(AppSpace.space4),
                              decoration: BoxDecoration(
                                color: context.c.bgRaised,
                                border: Border.all(color: line),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radiusMd),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.location_on_outlined,
                                      size: 20, color: inkMuted),
                                  const SizedBox(width: AppSpace.space3),
                                  Expanded(
                                    child: Text(
                                      address,
                                      style: AppText.bodyMd.copyWith(
                                        color: ink,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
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
                        color: bgBase,
                        border: Border(top: BorderSide(color: line)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (canModify && r.locationId != null)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _cancelling
                                    ? null
                                    : () => context.push(
                                          '/booking',
                                          extra: r.rescheduleArguments,
                                        ),
                                child:
                                    Text(context.l10n.buttonRescheduleDetail),
                              ),
                            ),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: _cancelling || !canModify
                                  ? null
                                  : () =>
                                      setState(() => _showCancelDialog = true),
                              child: Text(
                                context.l10n.buttonCancelBookingDetail,
                                style: AppText.bodySm.copyWith(color: inkMuted),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Cancel dialog
              if (_showCancelDialog) ...[
                GestureDetector(
                  onTap: () => setState(() => _showCancelDialog = false),
                  child: Container(color: context.c.scrim),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    child: Container(
                      margin: const EdgeInsets.all(AppSpace.space4),
                      padding: const EdgeInsets.all(AppSpace.space5),
                      decoration: BoxDecoration(
                        color: bgBase,
                        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
                        border: Border.all(color: line),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.cancelBookingDialogTitle,
                            style: AppText.headingMd.copyWith(color: ink),
                          ),
                          const SizedBox(height: AppSpace.space2),
                          Text(
                            context.l10n
                                .bookingCancelDialogBody(dateStr, timeStr),
                            style: AppText.bodyMd.copyWith(color: inkMuted),
                          ),
                          const SizedBox(height: AppSpace.space4),

                          // Warning card
                          Container(
                            padding: const EdgeInsets.all(AppSpace.space3),
                            decoration: BoxDecoration(
                              color: context.c.error.withValues(alpha: 0.1),
                              border: Border.all(
                                  color:
                                      context.c.error.withValues(alpha: 0.3)),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radiusMd),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline,
                                    size: 18, color: context.c.error),
                                const SizedBox(width: AppSpace.space3),
                                Expanded(
                                  child: Text(
                                    context.l10n.cancelWarning,
                                    style: AppText.bodySm
                                        .copyWith(color: context.c.error),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSpace.space4),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed:
                                  _cancelling ? null : () => _cancelRecord(r),
                              child: _cancelling
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : Text(context.l10n.buttonConfirmCancel),
                            ),
                          ),
                          const SizedBox(height: AppSpace.space2),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () =>
                                  setState(() => _showCancelDialog = false),
                              child: Text(
                                context.l10n.buttonKeepBooking,
                                style: AppText.bodyMd.copyWith(color: inkMuted),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  final String label;
  final String value;
  final Color line;
  final Color ink;
  final Color inkMuted;
  final bool isLast;
  final bool isTabular;
  final bool isAmount;

  const _KvRow({
    required this.label,
    required this.value,
    required this.line,
    required this.ink,
    required this.inkMuted,
    this.isLast = false,
    this.isTabular = false,
    this.isAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space3),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: AppText.bodySm.copyWith(color: inkMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: isAmount
                  ? AppText.amountMd.copyWith(color: ink)
                  : isTabular
                      ? AppText.tabular
                          .copyWith(color: ink, fontWeight: FontWeight.w600)
                      : AppText.bodyMd
                          .copyWith(color: ink, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final int attendance;
  const _StatusBadge({required this.attendance});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (attendance) {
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
        bg = context.c.bgOverlay;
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
