import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../domain/booking_provider.dart';
import '../my_bookings_screen.dart' show myBookingsProvider;
import '../../../../core/locale/l10n_extension.dart';

class ConfirmStep extends ConsumerStatefulWidget {
  final String companyId;
  final String? locationId;
  final VoidCallback onGoToDateTimeStep;
  final int? rescheduleRecordId;

  const ConfirmStep({
    super.key,
    required this.companyId,
    required this.onGoToDateTimeStep,
    this.locationId,
    this.rescheduleRecordId,
  });

  @override
  ConsumerState<ConfirmStep> createState() => _ConfirmStepState();
}

class _ConfirmStepState extends ConsumerState<ConfirmStep> {
  final _commentController = TextEditingController();
  bool _loading = false;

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
        rawMessage.toLowerCase().contains('not available at the selected time')) {
      return (message: 'Это время уже занято.\nВыберите другой слот.', goBack: true);
    }
    if (errorCode == 436 || rawMessage.toLowerCase().contains('no team member')) {
      return (
        message: 'Нет свободных мастеров на это время.\nВыберите другое время.',
        goBack: true,
      );
    }
    if (errorCode == 431 || rawMessage.toLowerCase().contains('phone')) {
      return (
        message: 'Неверный формат номера телефона.\nВведите в формате +374XXXXXXXX.',
        goBack: false,
      );
    }
    if (errorCode == 434) {
      return (
        message: 'Бронирование недоступно для этого номера телефона.',
        goBack: false,
      );
    }
    if (errorCode == 437) {
      return (
        message: 'Выбранное время пересекается с другой записью.\nВыберите другое время.',
        goBack: true,
      );
    }
    if (status == 401 || status == 403) {
      return (message: 'Ошибка авторизации. Попробуйте позже.', goBack: false);
    }
    return (
      message: rawMessage.isNotEmpty
          ? rawMessage
          : 'Не удалось создать запись. Попробуйте ещё раз.',
      goBack: false,
    );
  }

  Future<void> _showErrorDialog(String message, {required bool goBack}) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.error_outline, size: 40),
        title: const Text('Не получилось'),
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
            child: Text(goBack ? 'Выбрать другое время' : 'Понятно'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm() async {
    final draft = ref.read(bookingDraftProvider);
    final service = draft.selectedService;
    final staff = draft.selectedStaff;
    final date = draft.selectedDate;
    final time = draft.selectedTime;

    if (service == null || date == null || time == null) return;

    setState(() => _loading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      final fullname = user?.userMetadata?['full_name'] as String? ?? 'Клиент';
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

      if (phone.isEmpty) {
        await _showErrorDialog(
            'Телефон не указан в профиле. Добавьте его в Профиле → Редактировать.',
            goBack: false);
        setState(() => _loading = false);
        return;
      }

      final datetime = draft.selectedDatetime ??
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}T$time:00';

      // === При переносе: сначала отменяем старую запись ===
      if (widget.rescheduleRecordId != null) {
        FunctionResponse cancelResult;
        try {
          cancelResult = await Supabase.instance.client.functions.invoke(
            'altegio-cancel',
            body: {
              'company_id': widget.companyId,
              'record_id': widget.rescheduleRecordId,
            },
          );
        } catch (_) {
          await _showErrorDialog('Нет соединения. Проверьте интернет и попробуйте снова.',
              goBack: false);
          setState(() => _loading = false);
          return;
        }
        if (cancelResult.status != 200) {
          await _showErrorDialog(
              'Не удалось отменить старую запись. Попробуйте ещё раз.',
              goBack: false);
          setState(() => _loading = false);
          return;
        }
      }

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
            if (_commentController.text.trim().isNotEmpty)
              'comment': _commentController.text.trim(),
          },
        );
      } catch (_) {
        final msg = widget.rescheduleRecordId != null
            ? 'Старая запись отменена, но создать новую не удалось. Пожалуйста, запишитесь снова.'
            : 'Нет соединения. Проверьте интернет и попробуйте снова.';
        await _showErrorDialog(msg, goBack: false);
        return;
      }

      if (bookResult.status != 200) {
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
        final firstRecord = (bookData['data'] as List?)?.firstOrNull as Map<String, dynamic>?;
        final recordId = firstRecord?['record_id'] as int?;
        final recordHash = firstRecord?['record_hash'] as String?;
        await Supabase.instance.client.from('bookings').insert({
          'user_id': user?.id,
          'location_id': widget.locationId,
          'altegio_record_id': recordId,
          'record_hash': recordHash,
          'service_name': service.name,
          'staff_name': staff?.name ?? 'Любой мастер',
          'datetime': datetime,
          'duration_minutes': service.durationMinutes,
          'price': service.price,
        });
      } catch (_) {}

      ref.invalidate(myBookingsProvider);
      if (mounted) {
        context.go('/booking/success', extra: {
          'service': service.name,
          'staff': staff?.name ?? 'Любой мастер',
          'datetime': datetime,
          'price': service.price,
          'isReschedule': widget.rescheduleRecordId != null,
        });
      }
    } catch (e) {
      await _showErrorDialog('Нет соединения. Проверьте интернет и попробуйте снова.',
          goBack: false);
    } finally {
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

    // Bonus estimate: 10% of price
    final bonusEstimate = service != null ? (service.price * 0.1).round() : 0;
    final bonusPct = '10%';

    // Format when
    String whenStr = '—';
    if (date != null && time != null) {
      const weekdays = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];
      const months = [
        '', 'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
        'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'
      ];
      whenStr =
          '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month]} · $time';
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.space5, AppSpace.space3, AppSpace.space5, AppSpace.space8),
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
                      _KvRow(label: context.l10n.detailLabelSalon, value: 'Dude\'s на Пушкина',
                          ink: ink, inkMuted: inkMuted, line: line),
                      _KvRow(label: context.l10n.detailLabelBarber, value: staff?.name ?? 'Любой мастер',
                          ink: ink, inkMuted: inkMuted, line: line),
                      _KvRow(label: context.l10n.detailLabelService, value: service?.name ?? '—',
                          ink: ink, inkMuted: inkMuted, line: line),
                      _KvRow(label: context.l10n.detailLabelWhen, value: whenStr,
                          isTabular: true, ink: ink, inkMuted: inkMuted, line: line),
                      _KvRow(label: 'Длительность',
                          value: service != null
                              ? '${service.durationMinutes} мин'
                              : '—',
                          isTabular: true, ink: ink, inkMuted: inkMuted, line: line),
                      _KvRow(
                        label: 'Цена',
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
                Text('КОММЕНТАРИЙ МАСТЕРУ · НЕОБЯЗАТЕЛЬНО',
                    style: AppText.caption.copyWith(color: inkMuted)),
                const SizedBox(height: AppSpace.space2),
                TextFormField(
                  controller: _commentController,
                  minLines: 3,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  style: AppText.bodyMd.copyWith(color: ink),
                  decoration: InputDecoration(
                    hintText: 'Например: виски короче, чем в прошлый раз',
                    hintStyle:
                        AppText.bodyMd.copyWith(color: inkMuted),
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
                              'За этот визит начислим',
                              style: AppText.bodySm.copyWith(
                                color: inkInverse.withValues(alpha: 0.65),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '+$bonusEstimate бонусов',
                              style: AppText.amountMd
                                  .copyWith(color: inkInverse),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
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
                            ? 'Старая запись будет отменена, как только новая подтверждена.'
                            : 'Оплата на месте. Отмена — не позже чем за 2 часа до визита.',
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
                  ? const SizedBox(width: 20, height: 20)
                  : Text(widget.rescheduleRecordId != null
                      ? 'ИЗМЕНИТЬ ЗАПИСЬ'
                      : 'ПОДТВЕРДИТЬ ЗАПИСЬ'),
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
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: line)),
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
