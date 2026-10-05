import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../domain/admin_provider.dart';

class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(adminClientsProvider);
    final totalClients = clientsAsync.valueOrNull?.length ?? 0;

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

    final reminders = [
      _Reminder(
        offset: context.l10n.reminderOffset1,
        preview: context.l10n.reminderPreview1,
        sendsAt: context.l10n.reminderSendsAt1,
        enabled: true,
      ),
      _Reminder(
        offset: context.l10n.reminderOffset2,
        preview: context.l10n.reminderPreview2,
        sendsAt: context.l10n.reminderSendsAt2,
        enabled: true,
      ),
      _Reminder(
        offset: context.l10n.reminderOffset3,
        preview: context.l10n.reminderPreview3,
        sendsAt: context.l10n.reminderSendsAt3,
        enabled: true,
      ),
      _Reminder(
        offset: context.l10n.reminderOffset4,
        preview: context.l10n.reminderPreview4,
        sendsAt: context.l10n.reminderSendsAt4,
        enabled: false,
      ),
    ];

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
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space5, vertical: AppSpace.space4),
              children: [
                Text(
                  context.l10n.remindersDescriptionNote,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space3),

                ...reminders.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.space3),
                      child: GestureDetector(
                        onTap: () =>
                            context.push('/admin/reminders/edit'),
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(r.offset,
                                            style: AppText.bodySm.copyWith(
                                                color: context.c.ink)),
                                        if (!r.enabled) ...[
                                          const SizedBox(width: AppSpace.space2),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: AppSpace.space2,
                                                vertical: 1),
                                            decoration: BoxDecoration(
                                              color: context.c.bgBase,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppRadius.radiusPill),
                                              border: Border.all(
                                                  color: context.c.line),
                                            ),
                                            child: Text(context.l10n.reminderDisabledBadge,
                                                style: AppText.caption.copyWith(
                                                    color:
                                                        context.c.inkMuted)),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(r.preview,
                                        style: AppText.caption.copyWith(
                                            color: context.c.inkMuted)),
                                    Text(r.sendsAt,
                                        style: AppText.caption.copyWith(
                                            color: r.enabled
                                                ? context.c.accent
                                                : context.c.inkFaint)),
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
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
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

class _Reminder {
  final String offset;
  final String preview;
  final String sendsAt;
  final bool enabled;
  const _Reminder({
    required this.offset,
    required this.preview,
    required this.sendsAt,
    required this.enabled,
  });
}
