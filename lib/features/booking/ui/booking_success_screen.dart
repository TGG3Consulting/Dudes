import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../core/locale/l10n_extension.dart';
import '../../bonuses/domain/bonus_provider.dart' show bonusPercentProvider;
import '../domain/salon_time.dart';

class BookingSuccessScreen extends ConsumerWidget {
  final String serviceName;
  final String staffName;
  final String datetime;
  final double? price;
  final String? address;

  const BookingSuccessScreen({
    super.key,
    required this.serviceName,
    required this.staffName,
    required this.datetime,
    this.price,
    this.address,
  });

  String _formatDatetime(String dt, String lang) {
    try {
      final instant = parseSalonDateTime(dt);
      if (instant == null) return dt;
      final d = salonWallTime(instant);
      final time =
          '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
      return '${DateFormat('E, d MMMM', lang).format(d)} · $time';
    } catch (_) {
      return dt;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bonusFraction = ref.watch(bonusPercentProvider);
    final bonus = price != null ? (price! * bonusFraction).round() : 0;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final bgRaised = context.c.bgRaised;
    final line = context.c.line;

    final lang = Localizations.localeOf(context).languageCode;
    final formattedDt = _formatDatetime(datetime, lang);

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        actions: [
          IconButton(
            icon: Icon(Icons.close, size: 20, color: context.c.ink),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.space5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: AppSpace.space6),

                    // Success icon
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: context.c.accent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child:
                            Icon(Icons.check, size: 28, color: context.c.accent),
                      ),
                    ),

                    const SizedBox(height: AppSpace.space4 + AppSpace.space2),

                    Text(
                      context.l10n.bookingCreatedHeading,
                      textAlign: TextAlign.center,
                      style: AppText.headingLg.copyWith(color: ink),
                    ),

                    const SizedBox(height: AppSpace.space6),

                    // Details card
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: bgRaised,
                        border: Border.all(color: line),
                        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      ),
                      child: Column(
                        children: [
                          _KvRow(
                              label: context.l10n.detailLabelWhen,
                              value: formattedDt,
                              isTabular: true,
                              ink: ink,
                              inkMuted: inkMuted,
                              line: line),
                          _KvRow(
                              label: context.l10n.detailLabelBarber,
                              value: staffName,
                              ink: ink,
                              inkMuted: inkMuted,
                              line: line),
                          _KvRow(
                              label: context.l10n.detailLabelService,
                              value: serviceName,
                              ink: ink,
                              inkMuted: inkMuted,
                              line: line),
                          if (address?.isNotEmpty == true) _KvRow(
                              label: context.l10n.detailLabelSalon,
                              value: address!,
                              ink: ink,
                              inkMuted: inkMuted,
                              line: line),
                          if (price != null) ...[
                            _KvRow(
                                label: context.l10n.detailLabelPayOnSite,
                                value: '${price!.toInt()} ֏',
                                isAmount: true,
                                ink: ink,
                                inkMuted: inkMuted,
                                line: line),
                            _KvRow(
                              label: context.l10n.detailLabelBonusCredit,
                              value: '+$bonus',
                              isOrange: true,
                              isLast: true,
                              ink: ink,
                              inkMuted: inkMuted,
                              line: line,
                            ),
                          ] else
                            _KvRow(
                              label: context.l10n.detailLabelBonusCredit,
                              value: '+$bonus',
                              isOrange: true,
                              isLast: true,
                              ink: ink,
                              inkMuted: inkMuted,
                              line: line,
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpace.space4),

                    // Push reminder hint
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.notifications_outlined,
                            size: 18, color: inkMuted),
                        const SizedBox(width: AppSpace.space2),
                        Expanded(
                          child: Text(
                            context.l10n.bookingReminderHint,
                            style:
                                AppText.bodySm.copyWith(color: inkMuted),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/my-bookings'),
                      child: Text(context.l10n.buttonMyBookings),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => context.go('/home'),
                      child: Text(
                        context.l10n.buttonGoHome,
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
    );
  }
}

class _KvRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  final bool isTabular;
  final bool isAmount;
  final bool isOrange;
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
    this.isOrange = false,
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
            width: 130,
            child: Text(label,
                style: AppText.bodySm.copyWith(color: inkMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: isOrange
                  ? AppText.amountMd.copyWith(color: context.c.accent)
                  : isAmount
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
