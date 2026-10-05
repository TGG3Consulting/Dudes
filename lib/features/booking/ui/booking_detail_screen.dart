import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../locations/domain/location_provider.dart';
import 'my_bookings_screen.dart';
import '../../../core/locale/l10n_extension.dart';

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

  Future<void> _cancelRecord(String companyId) async {
    final recordId = int.tryParse(widget.id);
    if (recordId == null) return;
    setState(() { _showCancelDialog = false; _cancelling = true; });
    try {
      final result = await Supabase.instance.client.functions.invoke(
        'altegio-cancel',
        body: {'company_id': companyId, 'record_id': recordId},
      );
      if (!mounted) return;
      if (result.status == 200) {
        ref.invalidate(myBookingsProvider);
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось отменить запись')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка соединения')),
        );
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  String _formatDatetime(DateTime dt) {
    const weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    const months = [
      '', 'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
      'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'
    ];
    final wd = weekdays[dt.weekday - 1];
    return '$wd, ${dt.day} ${months[dt.month]}';
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final line = context.c.line;
    final selectedLocation = ref.watch(selectedLocationProvider);
    final companyId = selectedLocation?.altegioBranchId?.toString() ?? '40432';

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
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
              Text('Не удалось загрузить запись',
                  style: AppText.bodyMd.copyWith(color: ink)),
            ],
          ),
        ),
        data: (bookings) {
          AltegioRecord? record;
          try {
            record = bookings.firstWhere(
                (b) => b.id.toString() == widget.id);
          } catch (_) {}

          if (record == null) {
            return Center(
              child: Text('Запись не найдена',
                  style: AppText.bodyMd.copyWith(color: inkMuted)),
            );
          }

          final r = record;
          final dateStr = _formatDatetime(r.datetime.toLocal());
          final timeStr = _formatTime(r.datetime.toLocal());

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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.l10n.detailHeaderTomorrow(dateStr),
                                        style: AppText.caption.copyWith(
                                          color: context.c.accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpace.space1),
                                      Text(
                                        timeStr,
                                        style: AppText.headingXl.copyWith(color: ink),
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
                                    value: '45 мин',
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

                          // Location card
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
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.l10n.locationAddress,
                                        style: AppText.bodyMd.copyWith(
                                            color: ink,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        context.l10n.locationOpenInMaps,
                                        style: AppText.bodySm
                                            .copyWith(color: inkMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right, color: inkMuted),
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
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: _cancelling ? null : () => context.push(
                                '/booking',
                                extra: {'rescheduleRecordId': int.tryParse(widget.id)},
                              ),
                              child: const Text('ПЕРЕНЕСТИ'),
                            ),
                          ),
                          const SizedBox(height: AppSpace.space2),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: _cancelling ? null : () =>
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
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusLg),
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
                            context.l10n.bookingCancelDialogBody(dateStr, timeStr),
                            style: AppText.bodyMd.copyWith(color: inkMuted),
                          ),
                          const SizedBox(height: AppSpace.space4),

                          // Warning card
                          Container(
                            padding: const EdgeInsets.all(AppSpace.space3),
                            decoration: BoxDecoration(
                              color: context.c.error.withValues(alpha: 0.1),
                              border:
                                  Border.all(color: context.c.error.withValues(alpha: 0.3)),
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
                              onPressed: _cancelling ? null : () => _cancelRecord(companyId),
                              child: _cancelling
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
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
            child: Text(label,
                style: AppText.bodySm.copyWith(color: inkMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: isAmount
                  ? AppText.amountMd.copyWith(color: ink)
                  : isTabular
                      ? AppText.tabular.copyWith(
                          color: ink, fontWeight: FontWeight.w600)
                      : AppText.bodyMd.copyWith(
                          color: ink, fontWeight: FontWeight.w600),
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
        style: AppText.caption.copyWith(
            color: fg, fontWeight: FontWeight.w700),
      ),
    );
  }
}
