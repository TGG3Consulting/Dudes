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

class VisitsHistoryScreen extends ConsumerStatefulWidget {
  const VisitsHistoryScreen({super.key});

  @override
  ConsumerState<VisitsHistoryScreen> createState() =>
      _VisitsHistoryScreenState();
}

class _VisitsHistoryScreenState extends ConsumerState<VisitsHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final visitsAsync = ref.watch(adminVisitsHistoryProvider);
    final visits = visitsAsync.valueOrNull ?? [];
    final total = visits.length;
    final totalAmount =
        visits.fold<double>(0, (s, v) => s + v.amount).toInt();

    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 2),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text('Admin',
          style: AppText.caption.copyWith(color: context.c.accent)),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.visitsTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, size: 20, color: context.c.ink),
            onPressed: () {},
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space5, vertical: AppSpace.space4),
        children: [
          const SizedBox(height: AppSpace.space4),

          // Count row
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted),
                    children: [
                      const TextSpan(text: 'Визитов '),
                      TextSpan(
                        text: '$total',
                        style: AppText.caption.copyWith(color: context.c.ink),
                      ),
                    ],
                  ),
                ),
              ),
              Text('на $totalAmount ֏',
                  style: AppText.tabular.copyWith(color: context.c.inkMuted)),
            ],
          ),
          const SizedBox(height: AppSpace.space4),

          if (visitsAsync.isLoading)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: AppSpace.space4),
              child: Text('Загрузка...',
                  style: AppText.bodySm
                      .copyWith(color: context.c.inkMuted)),
            )
          else if (visits.isEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: AppSpace.space4),
              child: Text(context.l10n.noConfirmedVisits,
                  style: AppText.bodySm
                      .copyWith(color: context.c.inkMuted)),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: context.c.bgRaised,
                borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                border: Border.all(color: context.c.line),
              ),
              child: Column(
                children: visits.asMap().entries.map((e) {
                  final i = e.key;
                  final v = e.value;
                  final isLast = i == visits.length - 1;
                  return _VisitRow(visit: v, isLast: isLast);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _VisitRow extends StatelessWidget {
  final VisitHistoryEntry visit;
  final bool isLast;

  const _VisitRow({required this.visit, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space3),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: context.c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date + time column
          SizedBox(
            width: 52,
            child: Text(
              '${visit.dateLabel}\n${visit.timeLabel}',
              style: AppText.tabular.copyWith(color: context.c.ink),
            ),
          ),
          const SizedBox(width: AppSpace.space3),

          // Client + service
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.displayName,
                  style: AppText.bodySm.copyWith(color: context.c.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  visit.serviceName ?? '—',
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.space3),

          // Bonus
          Text(
            '+${visit.amount.toInt()} ֏',
            style: AppText.tabular.copyWith(color: context.c.accent),
          ),
        ],
      ),
    );
  }
}
