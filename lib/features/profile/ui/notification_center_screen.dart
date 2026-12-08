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
import '../../notifications/domain/notification_models.dart';
import '../../notifications/domain/notification_provider.dart';
import '../../../core/locale/l10n_extension.dart';

class NotificationCenterScreen extends ConsumerWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);

    return Scaffold(
      // ThemeToggleButton is rendered automatically via DudesAppBar(withThemeToggle: true)
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: context.l10n.notificationCenterTitle,
        actions: [
          notifAsync.maybeWhen(
            data: (list) {
              final hasUnread = list.any((n) => !n.isRead);
              if (!hasUnread) return const SizedBox.shrink();
              return TextButton(
                onPressed: () async {
                  final userId = Supabase.instance.client.auth.currentUser?.id;
                  if (userId == null) return;
                  await markAllNotificationsRead(userId);
                  ref.invalidate(notificationsProvider);
                },
                child: Text(
                  context.l10n.markAllReadButton,
                  style: AppText.bodySm.copyWith(color: context.c.accent),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: notifAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: context.c.error),
              const SizedBox(height: AppSpace.space3),
              Text(context.l10n.notificationsLoadError),
              const SizedBox(height: AppSpace.space3),
              ElevatedButton(
                onPressed: () => ref.invalidate(notificationsProvider),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
        data: (list) {
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.space5,
                vertical: AppSpace.space4,
              ),
              children: [
                ...list.map(
                  (n) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.space3),
                    child: _NotificationTile(
                      notification: n,
                      onTap: () async {
                        if (!n.isRead) {
                          await markNotificationRead(n.id);
                          ref.invalidate(notificationsProvider);
                        }
                        final route = n.data['route'] as String?;
                        if (route != null && context.mounted) {
                          context.push(route);
                        }
                      },
                    ),
                  ),
                ),
                if (list.isEmpty) ...[
                  const SizedBox(height: AppSpace.space8),
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: context.c.bgRaised,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.c.line),
                      ),
                      child: Icon(
                        Icons.notifications_outlined,
                        size: 28,
                        color: context.c.inkMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space4),
                  Center(
                    child: Text(
                      context.l10n.emptyNotificationsTitle,
                      style: AppText.headingSm.copyWith(color: context.c.ink),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space2),
                  Center(
                    child: Text(
                      context.l10n.emptyNotificationsBody,
                      textAlign: TextAlign.center,
                      style: AppText.bodyMd.copyWith(color: context.c.inkMuted),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  IconData get _icon {
    switch (notification.type) {
      case 'booking_reminder': return Icons.notifications_outlined;
      case 'order_status':     return Icons.shopping_bag_outlined;
      case 'promo':            return Icons.star_outline;
      case 'bonus':            return Icons.monetization_on_outlined;
      default:                 return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('d MMMM · HH:mm', Localizations.localeOf(context).languageCode).format(notification.createdAt.toLocal());
    final isUnread = !notification.isRead;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.space4),
        decoration: BoxDecoration(
          color: context.c.bgRaised,
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          border: Border.all(
            color: isUnread ? context.c.accent : context.c.line,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // tile--sm: 32px square
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isUnread ? context.c.accentWash : context.c.bgBase,
                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              ),
              child: Icon(
                _icon,
                size: 16,
                color: isUnread ? context.c.accent : context.c.inkMuted,
              ),
            ),
            const SizedBox(width: AppSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: AppText.bodySm.copyWith(
                      color: context.c.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpace.space1),
                  Text(
                    notification.body,
                    style: AppText.caption.copyWith(color: context.c.inkMuted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpace.space1),
                  Text(
                    dateStr,
                    style: AppText.caption.copyWith(color: context.c.inkFaint),
                  ),
                ],
              ),
            ),
            if (isUnread) ...[
              const SizedBox(width: AppSpace.space2),
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: AppSpace.space1),
                decoration: BoxDecoration(
                  color: context.c.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
