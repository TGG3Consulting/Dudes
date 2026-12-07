import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../domain/booking_models.dart';
import '../../domain/booking_provider.dart';
import '../../domain/salon_time.dart';
import 'booking_widgets.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../core/locale/locale_provider.dart';

class DateTimeStep extends ConsumerStatefulWidget {
  final String companyId;
  final VoidCallback onNext;

  const DateTimeStep({super.key, required this.companyId, required this.onNext});

  @override
  ConsumerState<DateTimeStep> createState() => _DateTimeStepState();
}

class _DateTimeStepState extends ConsumerState<DateTimeStep> {
  // Show 7 days from today
  late DateTime _selectedDate;
  final DateTime _today = salonWallTime(DateTime.now());

  @override
  void initState() {
    super.initState();
    final draft = ref.read(bookingDraftProvider);
    final saved = draft.browsingDate ?? draft.selectedDate;
    _selectedDate = saved != null &&
            _formatDate(saved).compareTo(_formatDate(_today)) >= 0 &&
            _formatDate(saved).compareTo(_formatDate(_today.add(const Duration(days: 6)))) <= 0
        ? saved
        : _today;
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _shortDay(DateTime d, String lang) =>
      DateFormat.E(lang).format(d);

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final service = draft.selectedService;
    final staff = draft.selectedStaff;
    final lang = ref.watch(localeProvider).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final bgRaised = context.c.bgRaised;
    final line = context.c.line;
    final faint = context.c.inkFaint;

    if (service == null) {
      return Center(
          child: Text(context.l10n.selectServiceFirst,
              style: AppText.bodyMd.copyWith(color: inkMuted)));
    }

    // 7 days starting today
    final days = List.generate(7, (i) => _today.add(Duration(days: i)));

    final slotsAsync = ref.watch(altegioSlotsProvider(SlotsParams(
      companyId: widget.companyId,
      staffId: staff?.altegioId ?? -1,
      date: _formatDate(_selectedDate),
      serviceId: service.altegioId,
    )));

    // Group slots by period
    List<TimeSlotModel> morning = [];
    List<TimeSlotModel> day = [];
    List<TimeSlotModel> evening = [];

    if (slotsAsync is AsyncData<List<TimeSlotModel>>) {
      for (final slot in slotsAsync.value) {
        final parts = slot.time.split(':');
        final hour = int.tryParse(parts.first) ?? 0;
        if (hour < 12) {
          morning.add(slot);
        } else if (hour < 17) {
          day.add(slot);
        } else {
          evening.add(slot);
        }
      }
    }

    // Dock summary
    final shortDateStr =
        DateFormat('E, d MMMM', lang).format(_selectedDate);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.space5, AppSpace.space3, AppSpace.space5, AppSpace.space6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Steps + subtitle
                BookingStepDots(current: 2, total: 3),
                const SizedBox(height: AppSpace.space2),
                Text(
                  staff != null
                      ? context.l10n.step3SubtitleTemplate(staff.name)
                      : context.l10n.step3SubtitleAnyStaff,
                  style: AppText.bodySm.copyWith(color: inkMuted),
                ),
                const SizedBox(height: AppSpace.space4),

                // Days row — horizontal scroll of 62px cards
                SizedBox(
                  height: 62,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(width: AppSpace.space2),
                    itemBuilder: (context, i) {
                      final d = days[i];
                      final isSelected = _formatDate(d) == _formatDate(_selectedDate);
                      final isPast = d.isBefore(DateTime(_today.year, _today.month, _today.day));
                      return GestureDetector(
                        onTap: isPast || isSelected
                            ? null
                            : () => setState(() {
                                  _selectedDate = d;
                                  draft.browsingDate = d;
                                  draft.clearSlot();
                                }),
                        child: Container(
                          width: 62,
                          decoration: BoxDecoration(
                            color: isSelected ? context.c.accent : bgRaised,
                            border: Border.all(
                                color: isSelected ? context.c.accent : line),
                            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _shortDay(d, lang),
                                style: AppText.caption.copyWith(
                                  color: isSelected
                                      ? context.c.onAccent.withValues(alpha: 0.7)
                                      : inkMuted,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                '${d.day}',
                                style: AppText.amountMd.copyWith(
                                  color: isPast
                                      ? faint
                                      : isSelected
                                          ? context.c.onAccent
                                          : ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: AppSpace.space4),

                // Slots
                slotsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi_off_rounded,
                            size: 40, color: inkMuted),
                        const SizedBox(height: AppSpace.space2),
                        Text(context.l10n.slotsLoadError,
                            style:
                                AppText.bodySm.copyWith(color: inkMuted)),
                        const SizedBox(height: AppSpace.space2),
                        TextButton(
                          onPressed: () =>
                              ref.invalidate(altegioSlotsProvider),
                          child: Text(context.l10n.retry),
                        ),
                      ],
                    ),
                  ),
                  data: (slots) {
                    if (slots.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppSpace.space6),
                        child: Center(
                          child: Text(
                            context.l10n.noSlotsForDay,
                            style:
                                AppText.bodyMd.copyWith(color: inkMuted),
                          ),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (morning.isNotEmpty) ...[
                          Text(context.l10n.periodMorning,
                              style: AppText.caption
                                  .copyWith(color: inkMuted)),
                          const SizedBox(height: AppSpace.space2),
                          _SlotsGrid(
                              slots: morning,
                              selectedTime: draft.selectedTime,
                              isDark: isDark,
                              onTap: (slot) => _selectSlot(slot)),
                          const SizedBox(height: AppSpace.space4),
                        ],
                        if (day.isNotEmpty) ...[
                          Text(context.l10n.periodDay,
                              style: AppText.caption
                                  .copyWith(color: inkMuted)),
                          const SizedBox(height: AppSpace.space2),
                          _SlotsGrid(
                              slots: day,
                              selectedTime: draft.selectedTime,
                              isDark: isDark,
                              onTap: (slot) => _selectSlot(slot)),
                          const SizedBox(height: AppSpace.space4),
                        ],
                        if (evening.isNotEmpty) ...[
                          Text(context.l10n.periodEvening,
                              style: AppText.caption
                                  .copyWith(color: inkMuted)),
                          const SizedBox(height: AppSpace.space2),
                          _SlotsGrid(
                              slots: evening,
                              selectedTime: draft.selectedTime,
                              isDark: isDark,
                              onTap: (slot) => _selectSlot(slot)),
                          const SizedBox(height: AppSpace.space4),
                        ],
                        // Legend
                        Row(
                          children: [
                            _SlotChip(
                                time: '',
                                isAvailable: true,
                                isSelected: false,
                                isDark: isDark,
                                size: 26,
                                onTap: null),
                            const SizedBox(width: AppSpace.space2),
                            Text(context.l10n.slotAvailable,
                                style: AppText.bodySm
                                    .copyWith(color: inkMuted)),
                            const SizedBox(width: AppSpace.space4),
                            _SlotChip(
                                time: '',
                                isAvailable: false,
                                isSelected: false,
                                isDark: isDark,
                                size: 26,
                                onTap: null),
                            const SizedBox(width: AppSpace.space2),
                            Text(context.l10n.slotOccupied,
                                style: AppText.bodySm
                                    .copyWith(color: faint)),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // Dock with summary
        if (draft.selectedTime != null)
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
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$shortDateStr · ${draft.selectedTime}',
                            style: AppText.tabular
                                .copyWith(color: inkMuted),
                          ),
                          Text(
                            '${service.name} · ${service.price.toInt()} ֏',
                            style: AppText.bodyMd
                                .copyWith(color: ink, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.space3),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: draft.selectedTime != null ? widget.onNext : null,
                    child: Text(context.l10n.bookingStepNextButton),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _selectSlot(TimeSlotModel slot) {
    final d = ref.read(bookingDraftProvider);
    d.selectedDate = _selectedDate;
    d.selectedTime = slot.time;
    d.selectedDatetime = slot.datetime;
    setState(() {});
  }

}

class _SlotsGrid extends StatelessWidget {
  final List<TimeSlotModel> slots;
  final String? selectedTime;
  final bool isDark;
  final void Function(TimeSlotModel) onTap;

  const _SlotsGrid({
    required this.slots,
    required this.selectedTime,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.space2,
      runSpacing: AppSpace.space2,
      children: slots.map((slot) {
        return _SlotChip(
          time: slot.time,
          isAvailable: true,
          isSelected: slot.time == selectedTime,
          isDark: isDark,
          onTap: () => onTap(slot),
        );
      }).toList(),
    );
  }
}

class _SlotChip extends StatelessWidget {
  final String time;
  final bool isAvailable;
  final bool isSelected;
  final bool isDark;
  final double? size;
  final VoidCallback? onTap;

  const _SlotChip({
    required this.time,
    required this.isAvailable,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final faint = context.c.inkFaint;
    final bgRaised = context.c.bgRaised;
    final line = context.c.line;

    Color bgColor;
    Color textColor;
    Color borderColor;

    if (isSelected) {
      bgColor = context.c.accent;
      textColor = context.c.onAccent;
      borderColor = context.c.accent;
    } else if (!isAvailable) {
      bgColor = Colors.transparent;
      textColor = faint;
      borderColor = line;
    } else {
      bgColor = bgRaised;
      textColor = ink;
      borderColor = line;
    }

    final w = size ?? 72.0;
    final h = size ?? 36.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        ),
        alignment: Alignment.center,
        child: time.isNotEmpty
            ? Text(
                time,
                style: AppText.tabular.copyWith(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              )
            : null,
      ),
    );
  }
}
