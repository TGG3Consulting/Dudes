import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../domain/booking_models.dart';
import '../../domain/booking_provider.dart';
import '../my_bookings_screen.dart' show myBookingsProvider;
import '../../../bonuses/domain/bonus_provider.dart' show bonusPercentProvider;
import '../../../../core/locale/l10n_extension.dart';

class ConfirmStep extends ConsumerStatefulWidget {
  final String companyId;
  final String? locationId;
  final String locationName;
  final String locationAddress;
  final VoidCallback onGoToDateTimeStep;
  final int? rescheduleRecordId;

  const ConfirmStep({
    super.key,
    required this.companyId,
    required this.onGoToDateTimeStep,
    required this.locationName,
    required this.locationAddress,
    this.locationId,
    this.rescheduleRecordId,
  });

  @override
  ConsumerState<ConfirmStep> createState() => _ConfirmStepState();
}

class _ConfirmStepState extends ConsumerState<ConfirmStep> {
  late final TextEditingController _commentController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController(
      text: ref.read(bookingDraftProvider).comment,
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String _normalizePhone(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.startsWith('+374')) return cleaned;
    if (cleaned.startsWith('0')) return '+374${cleaned.substring(1)}';
    return '+374$cleaned';
  }

  ({String message, bool goBack}) _parseAltegioError(dynamic data, int status) {
    String rawMessage = '';
    int? errorCode;

    if (data is Map) {
      rawMessage = (data['meta'] as Map?)?['message'] as String? ?? '';
      final errors = data['errors'];
      if (errors is Map) {
        errorCode = errors['code'] as int?;
        rawMessage = errors['message'] as String? ?? rawMessage;
      }
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map) {
          errorCode = first['code'] as int?;
          rawMessage = first['message'] as String? ?? rawMessage;
        }
      }
    }

    if (errorCode == 433 ||
        rawMessage
            .toLowerCase()
            .contains('not available at the selected time')) {
      return (message: context.l10n.slotAlreadyTaken, goBack: true);
    }
    if (errorCode == 436 ||
        rawMessage.toLowerCase().contains('no team member')) {
      return (
        message: context.l10n.noFreeStaffForTime,
        goBack: true,
      );
    }
    if (errorCode == 431 || rawMessage.toLowerCase().contains('phone')) {
      return (
        message: context.l10n.invalidPhoneFormat,
        goBack: false,
      );
    }
    if (errorCode == 434) {
      return (
        message: context.l10n.bookingUnavailableForPhone,
        goBack: false,
      );
    }
    if (errorCode == 437) {
      return (
        message: context.l10n.timeOverlap,
        goBack: true,
      );
    }
    if (status == 401 || status == 403) {
      return (message: context.l10n.authError, goBack: false);
    }
    return (
      message:
          rawMessage.isNotEmpty ? rawMessage : context.l10n.bookingCreateError,
      goBack: false,
    );
  }

  Future<void> _showErrorDialog(String message, {required bool goBack}) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.error_outline, size: 40),
        title: Text(context.l10n.bookingFailedTitle),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (goBack) {
                ref.invalidate(altegioSlotsProvider);
                widget.onGoToDateTimeStep();
              }
            },
            child: Text(goBack
                ? context.l10n.chooseAnotherTime
                : context.l10n.understood),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm() async {
    final draft = ref.read(bookingDraftProvider);
    if (draft.isSubmitting) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = context.l10n;
    final comment = draft.comment.trim();
    final service = draft.selectedService;
    final staff = draft.selectedStaff;
    final date = draft.selectedDate;
    final time = draft.selectedTime;

    if (service == null || date == null || time == null) return;

    draft.isSubmitting = true;
    setState(() => _loading = true);

    try {
      final recordId = widget.rescheduleRecordId;
      if (recordId != null) {
        final datetime = draft.selectedDatetime ??
            '${DateFormat('yyyy-MM-dd').format(date)}T$time:00';
        final result = await Supabase.instance.client.functions.invoke(
          'altegio-reschedule',
          body: {
            'record_id': recordId,
            'location_id': widget.locationId,
            'company_id': widget.companyId,
            'service_ids': [service.altegioId],
            'staff_id': staff?.altegioId ?? 0,
            'datetime': datetime,
            if (comment.isNotEmpty) 'comment': comment,
          },
        );
        final data = result.data;
        if (!mounted) return;
        if (result.status != 200 || data is! Map || data['success'] != true) {
          await _showErrorDialog(l10n.bookingCreateError, goBack: false);
          return;
        }
        ref.invalidate(myBookingsProvider);
        context.go('/booking/success', extra: {
          'service': data['service_name'] ?? service.name,
          'staff': data['staff_name'] ?? staff?.name ?? l10n.anyStaff,
          'datetime': data['datetime'] ?? datetime,
          'price': data['price'] ?? service.price,
          'address': widget.locationAddress,
          'isReschedule': true,
          'syncPending': data['sync_pending'] == true,
        });
        return;
      }
      final user = Supabase.instance.client.auth.currentUser;
      final fullname =
          user?.userMetadata?['full_name'] as String? ?? l10n.defaultClientName;
      final email = user?.email ?? '';

      // Get phone from profile
      String phone = '';
      try {
        final profile = await Supabase.instance.client
            .from('profiles')
            .select('phone')
            .eq('id', user!.id)
            .single();
        phone = _normalizePhone(profile['phone'] as String? ?? '');
      } catch (_) {}

      if (!mounted) return;
      if (phone.isEmpty) {
        await _showErrorDialog(context.l10n.phoneNotInProfile, goBack: false);
        return;
      }

      final datetime = draft.selectedDatetime ??
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}T$time:00';

      final FunctionResponse bookResult;
      try {
        bookResult = await Supabase.instance.client.functions.invoke(
          'altegio-book',
          body: {
            'company_id': widget.companyId,
            'phone': phone,
            'fullname': fullname,
            'email': email,
            'service_ids': [service.altegioId],
            'staff_id': staff?.altegioId ?? 0,
            'datetime': datetime,
            if (comment.isNotEmpty) 'comment': comment,
          },
        );
      } catch (_) {
        await _showErrorDialog(l10n.noConnectionError, goBack: false);
        return;
      }

      if (bookResult.status != 200) {
        if (!mounted) return;
        final parsed = _parseAltegioError(bookResult.data, bookResult.status);
        await _showErrorDialog(parsed.message, goBack: parsed.goBack);
        return;
      }

      try {
        if (user?.id != null) {
          await Supabase.instance.client
              .from('profiles')
              .update({'phone': phone}).eq('id', user!.id);
        }
      } catch (_) {}

      try {
        final bookData = bookResult.data as Map<String, dynamic>? ?? {};
        final firstRecord =
            (bookData['data'] as List?)?.firstOrNull as Map<String, dynamic>?;
        final recordId =
            (firstRecord?['record_id'] ?? firstRecord?['id']) as int?;
        final recordHash = firstRecord?['record_hash'] as String?;
        await Supabase.instance.client.from('bookings').insert({
          'user_id': user?.id,
          'location_id': widget.locationId,
          'altegio_record_id': recordId,
          'record_hash': recordHash,
          'service_name': service.name,
          'staff_name': staff?.name ?? l10n.anyStaff,
          'datetime': datetime,
          'duration_minutes': service.durationMinutes,
          'price': service.price,
        });
      } catch (_) {}

      if (widget.rescheduleRecordId == null &&
          identical(container.read(bookingDraftProvider), draft)) {
        container.read(bookingProgressProvider.notifier).state = null;
        container.read(bookingDraftProvider.notifier).state = BookingDraft();
      }
      if (mounted) ref.invalidate(myBookingsProvider);
      if (mounted) {
        context.go('/booking/success', extra: {
          'service': service.name,
          'staff': staff?.name ?? l10n.anyStaff,
          'datetime': datetime,
          'price': service.price,
          'address': widget.locationAddress,
          'isReschedule': widget.rescheduleRecordId != null,
        });
      }
    } on FunctionException catch (error) {
      if (!mounted) return;
      final details = error.details;
      final message = bookingProviderAccessDenied(details)
          ? l10n.bookingProviderAccessUnavailable
          : l10n.bookingRescheduleFailed;
      await _showErrorDialog(message, goBack: false);
    } catch (_) {
      await _showErrorDialog(l10n.noConnectionError, goBack: false);
    } finally {
      draft.isSubmitting = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final service = draft.selectedService;
    final staff = draft.selectedStaff;
    final date = draft.selectedDate;
    final time = draft.selectedTime;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final bgRaised = context.c.bgRaised;
    final bgInverse = context.c.bgInverse;
    final inkInverse = context.c.inkInverse;
    final line = context.c.line;

    // Bonus estimate: read from loyalty tier settings
    final bonusFraction = ref.watch(bonusPercentProvider);
    final bonusEstimate =
        service != null ? (service.price * bonusFraction).round() : 0;
    final bonusPct = '${(bonusFraction * 100).round()}%';

    // Format when
    String whenStr = '—';
    if (date != null && time != null) {
      final lang = Localizations.localeOf(context).languageCode;
      whenStr = '${DateFormat('E, d MMMM', lang).format(date)} · $time';
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpace.space5, AppSpace.space3,
                AppSpace.space5, AppSpace.space8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // KV table card
                Container(
                  decoration: BoxDecoration(
                    color: bgRaised,
                    border: Border.all(color: line),
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                  ),
                  child: Column(
                    children: [
                      _KvRow(
                          label: context.l10n.detailLabelSalon,
                          value: widget.locationName,
                          ink: ink,
                          inkMuted: inkMuted,
                          line: line),
                      _KvRow(
                          label: context.l10n.detailLabelBarber,
                          value: staff?.name ?? context.l10n.anyStaff,
                          ink: ink,
                          inkMuted: inkMuted,
                          line: line),
                      _KvRow(
                          label: context.l10n.detailLabelService,
                          value: service?.name ?? '—',
                          ink: ink,
                          inkMuted: inkMuted,
                          line: line),
                      _KvRow(
                          label: context.l10n.detailLabelWhen,
                          value: whenStr,
                          isTabular: true,
                          ink: ink,
                          inkMuted: inkMuted,
                          line: line),
                      _KvRow(
                          label: context.l10n.detailLabelDuration,
                          value: service != null
                              ? context.l10n
                                  .durationMinutesValue(service.durationMinutes)
                              : '—',
                          isTabular: true,
                          ink: ink,
                          inkMuted: inkMuted,
                          line: line),
                      _KvRow(
                        label: context.l10n.detailLabelPrice,
                        value: service != null
                            ? '${service.price.toInt()} ֏'
                            : '—',
                        isLast: true,
                        isAmount: true,
                        ink: ink,
                        inkMuted: inkMuted,
                        line: line,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpace.space4),

                // Comment field
                Text(context.l10n.commentToMasterLabel,
                    style: AppText.caption.copyWith(color: inkMuted)),
                const SizedBox(height: AppSpace.space2),
                TextFormField(
                  controller: _commentController,
                  onChanged: (value) => draft.comment = value,
                  minLines: 3,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  style: AppText.bodyMd.copyWith(color: ink),
                  decoration: InputDecoration(
                    hintText: context.l10n.commentToMasterHint,
                    hintStyle: AppText.bodyMd.copyWith(color: inkMuted),
                  ),
                ),

                const SizedBox(height: AppSpace.space4),

                // Bonus card (card--inverse)
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: bgInverse,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.bonusWillBeEarned,
                              style: AppText.bodySm.copyWith(
                                color: inkInverse.withValues(alpha: 0.65),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              context.l10n.bonusEstimateText(bonusEstimate),
                              style:
                                  AppText.amountMd.copyWith(color: inkInverse),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: context.c.accent,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusPill),
                        ),
                        child: Text(
                          bonusPct,
                          style: AppText.caption.copyWith(
                              color: context.c.onAccent,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpace.space4),

                // Info row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 18, color: inkMuted),
                    const SizedBox(width: AppSpace.space2),
                    Expanded(
                      child: Text(
                        widget.rescheduleRecordId != null
                            ? context.l10n.rescheduleNote
                            : context.l10n.paymentAndCancelPolicy,
                        style: AppText.bodySm.copyWith(color: inkMuted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _confirm,
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(widget.rescheduleRecordId != null
                      ? context.l10n.editBookingButton
                      : context.l10n.confirmBookingButton),
            ),
          ),
        ),
      ],
    );
  }
}

class _KvRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  final bool isTabular;
  final bool isAmount;
  final Color ink;
  final Color inkMuted;
  final Color line;

  const _KvRow({
    required this.label,
    required this.value,
    required this.ink,
    required this.inkMuted,
    required this.line,
    this.isLast = false,
    this.isTabular = false,
    this.isAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpace.space4, vertical: 12),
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
