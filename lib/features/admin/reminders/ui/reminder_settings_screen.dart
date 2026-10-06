import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../domain/reminder_models.dart';
import '../domain/reminder_provider.dart';

class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  String _offsetLabel(BuildContext context, ReminderConfig r) {
    final p = r.offsetParts;
    final parts = <String>[];
    if (p.days > 0) parts.add('${p.days} ${context.l10n.unitDays}');
    if (p.hours > 0) parts.add('${p.hours} ${context.l10n.unitHours}');
    if (p.minutes > 0) parts.add('${p.minutes} ${context.l10n.unitMinutes}');
    return parts.isEmpty ? '0 ${context.l10n.unitMinutes}' : parts.join(' ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminderAsync = ref.watch(reminderConfigsProvider);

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

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.remindersTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: reminderAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${context.l10n.errorGeneric}: $e',
                        style: AppText.caption
                            .copyWith(color: context.c.inkMuted)),
                    const SizedBox(height: AppSpace.space3),
                    TextButton(
                      onPressed: () => ref.invalidate(reminderConfigsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (reminders) => ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.space5, vertical: AppSpace.space4),
                children: [
                  Text(
                    context.l10n.remindersDescriptionNote,
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted),
                  ),
                  const SizedBox(height: AppSpace.space3),

                  if (reminders.isEmpty) ...[
                    const SizedBox(height: AppSpace.space4),
                    Center(
                      child: Text(
                        context.l10n.addReminderButton,
                        style: AppText.caption
                            .copyWith(color: context.c.inkFaint),
                      ),
                    ),
                    const SizedBox(height: AppSpace.space4),
                  ],

                  ...reminders.map((r) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpace.space3),
                        child: GestureDetector(
                          onTap: () => context
                              .push('/admin/reminders/${r.id}'),
                          child: Container(
                            padding:
                                const EdgeInsets.all(AppSpace.space4),
                            decoration: BoxDecoration(
                              color: context.c.bgRaised,
                              borderRadius: BorderRadius.circular(
                                  AppRadius.radiusMd),
                              border: Border.all(color: context.c.line),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            _offsetLabel(context, r),
                                            style: AppText.bodySm.copyWith(
                                                color: context.c.ink),
                                          ),
                                          if (!r.isActive) ...[
                                            const SizedBox(
                                                width: AppSpace.space2),
                                            Container(
                                              padding: const EdgeInsets
                                                  .symmetric(
                                                  horizontal:
                                                      AppSpace.space2,
                                                  vertical: 1),
                                              decoration: BoxDecoration(
                                                color: context.c.bgBase,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AppRadius.radiusPill),
                                                border: Border.all(
                                                    color: context.c.line),
                                              ),
                                              child: Text(
                                                context.l10n
                                                    .reminderDisabledBadge,
                                                style: AppText.caption
                                                    .copyWith(
                                                        color: context
                                                            .c.inkMuted),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(r.body,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppText.caption.copyWith(
                                              color: context.c.inkMuted)),
                                      Text(
                                        r.isActive
                                            ? context.l10n.reminderActiveLabel
                                            : context.l10n
                                                .reminderDisabledBadge,
                                        style: AppText.caption.copyWith(
                                          color: r.isActive
                                              ? context.c.accent
                                              : context.c.inkFaint,
                                        ),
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
                      )),

                  Container(
                    padding: const EdgeInsets.all(AppSpace.space4),
                    decoration: BoxDecoration(
                      color: context.c.bgRaised,
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      border: Border.all(color: context.c.line),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline,
                            size: 20, color: context.c.inkMuted),
                        const SizedBox(width: AppSpace.space3),
                        Expanded(
                          child: Text(
                            context.l10n.reminderQuietHoursNote,
                            style: AppText.caption
                                .copyWith(color: context.c.inkMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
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
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/admin/reminders/new'),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addReminderButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
