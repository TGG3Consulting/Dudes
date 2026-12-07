import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../auth/domain/auth_provider.dart';
import '../../bonuses/domain/bonus_provider.dart';
import '../../bonuses/domain/bonus_models.dart';
import '../../shop/domain/shop_provider.dart';
import '../../locations/domain/location_provider.dart';
import '../../../core/locale/l10n_extension.dart';
import '../../../core/locale/locale_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _fmtBalance(double v) {
    final n = v.toInt();
    if (n >= 1000) {
      return '${n ~/ 1000} ${(n % 1000).toString().padLeft(3, '0')}';
    }
    return '$n';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final selectedSalon = ref.watch(activeSelectedLocationProvider);
    final profileAsync = ref.watch(profileProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final bonusAsync = ref.watch(userBonusProvider);
    final currentTierAsync = ref.watch(currentTierProvider);
    final ordersAsync = ref.watch(myOrdersProvider);
    final readyOrdersCount = ordersAsync.valueOrNull
            ?.where((o) => o.status == 'confirmed')
            .length ??
        0;

    final profile = profileAsync.valueOrNull;
    final fullName = profile?['full_name'] as String? ??
        user?.userMetadata?['full_name'] as String? ??
        '';
    final email = user?.email ?? '';
    final phone = profile?['phone'] as String? ??
        profile?['phone_number'] as String? ??
        '';
    final initials = _initials(fullName);

    final bonus = bonusAsync.valueOrNull;
    final currentTier = currentTierAsync.valueOrNull;
    final lang = ref.watch(localeProvider).languageCode;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: DudesAppBar(
        leading: Image.asset(
          isDark
              ? 'assets/images/dudes-logo-white.png'
              : 'assets/images/dudes-logo-black.png',
          height: 22,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
        title: Center(
          child: Text(
            context.l10n.profileTitle,
            style: AppText.headingSm.copyWith(color: context.c.ink),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, size: 20, color: context.c.ink),
            onPressed: () => context.push('/profile/edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space5,
          vertical: AppSpace.space4,
        ),
        children: [
          // User info row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: context.c.accentWash,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.c.accent),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: AppText.headingMd.copyWith(color: context.c.accent),
                ),
              ),
              const SizedBox(width: AppSpace.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (fullName.isNotEmpty)
                      Text(
                        fullName,
                        style: AppText.headingMd.copyWith(color: context.c.ink),
                      ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                      ),
                    if (phone.isNotEmpty)
                      Text(
                        phone,
                        style: AppText.tabular.copyWith(color: context.c.inkMuted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.space4),

          // Bonus card (card--inverse)
          GestureDetector(
            onTap: () => context.go('/bonuses'),
            child: Container(
              padding: const EdgeInsets.all(AppSpace.space4),
              decoration: BoxDecoration(
                color: context.c.bgInverse,
                borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.space2,
                              vertical: AppSpace.space1),
                          decoration: BoxDecoration(
                            color: context.c.accentWash,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusPill),
                            border: Border.all(color: context.c.accent),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, size: 12, color: context.c.accent),
                              const SizedBox(width: AppSpace.space1),
                              Flexible(
                                child: Text(
                                  currentTier?.localizedName(lang) ?? context.l10n.defaultTierName,
                                  style: AppText.caption
                                      .copyWith(color: context.c.accent),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpace.space1),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              _fmtBalance(bonus?.balance ?? 0),
                              style: AppText.amountMd
                                  .copyWith(color: context.c.inkInverse),
                            ),
                            const SizedBox(width: AppSpace.space2),
                            Flexible(
                              child: Text(
                                context.l10n.bonusesLabel,
                                style: AppText.bodySm.copyWith(
                                  color: context.c.inkInverse.withValues(alpha: 0.65),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: context.c.inkInverse.withValues(alpha: 0.65),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.space4),

          // Navigation kv card (card--tight)
          Container(
            decoration: BoxDecoration(
              color: context.c.bgRaised,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              border: Border.all(color: context.c.line),
            ),
            child: Column(
              children: [
                _NavRow(
                  icon: Icons.calendar_today_outlined,
                  label: context.l10n.myBookingsNavLabel,
                  onTap: () => context.push('/my-bookings'),
                  line: context.c.line,
                ),
                _NavRow(
                  icon: Icons.shopping_bag_outlined,
                  label: context.l10n.myOrdersNavLabel,
                  onTap: () => context.push('/orders'),
                  line: context.c.line,
                  trailing: readyOrdersCount > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.space2, vertical: 2),
                          decoration: BoxDecoration(
                            color: context.c.success.withValues(alpha: 0.15),
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusPill),
                          ),
                          child: Text(
                            readyOrdersCount == 1
                                ? context.l10n.ordersReadyBadge1
                                : context.l10n.ordersReadyBadgeN(readyOrdersCount),
                            style: AppText.caption
                                .copyWith(color: context.c.success),
                          ),
                        )
                      : null,
                ),
                _NavRow(
                  icon: Icons.monetization_on_outlined,
                  label: context.l10n.bonusesNavLabel,
                  onTap: () => context.go('/bonuses'),
                  line: context.c.line,
                ),
                _NavRow(
                  icon: Icons.location_on_outlined,
                  label: context.l10n.salonNavLabel,
                  onTap: () => context.push('/locations'),
                  line: context.c.line,
                  trailing: Flexible(
                    child: Text(
                      selectedSalon?.name ?? context.l10n.noSalonSelected,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                    ),
                  ),
                ),
                _NavRow(
                  icon: Icons.tune_outlined,
                  label: context.l10n.settingsNavLabel,
                  onTap: () => context.push('/profile/settings'),
                  line: context.c.line,
                ),
                _NavRow(
                  icon: Icons.notifications_outlined,
                  label: context.l10n.notificationsNavLabel,
                  onTap: () => context.push('/notifications'),
                  line: context.c.line,
                  trailing: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: context.c.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  isLast: true,
                ),
              ],
            ),
          ),

          // Admin card
          if (isAdmin) ...[
            const SizedBox(height: AppSpace.space4),
            GestureDetector(
              onTap: () => context.push('/admin'),
              child: Container(
                padding: const EdgeInsets.all(AppSpace.space4),
                decoration: BoxDecoration(
                  color: context.c.bgRaised,
                  borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                  border: Border.all(color: context.c.accent),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: context.c.accentWash,
                        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                      ),
                      child: Icon(Icons.tune_outlined,
                          size: 20, color: context.c.accent),
                    ),
                    const SizedBox(width: AppSpace.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.adminPanelTitle,
                            style: AppText.bodySm.copyWith(
                                color: context.c.ink,
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.l10n.adminPanelSubtitle,
                            style: AppText.caption
                                .copyWith(color: context.c.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: context.c.inkMuted),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: AppSpace.space5),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () async {
                await ref.read(authNotifierProvider.notifier).signOut();
              },
              child: Text(
                context.l10n.signOutButton,
                style: AppText.bodySm.copyWith(color: context.c.inkMuted),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.space6),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color line;
  final Widget? trailing;
  final bool isLast;

  const _NavRow({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.line,
    this.trailing,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space4, vertical: AppSpace.space3),
        decoration: BoxDecoration(
          border: isLast ? null : Border(bottom: BorderSide(color: line)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: context.c.ink),
            const SizedBox(width: AppSpace.space3),
            Expanded(
              child: Text(
                label,
                style: AppText.bodyMd.copyWith(color: context.c.ink),
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: AppSpace.space2),
            ],
            Icon(Icons.chevron_right, size: 18, color: context.c.inkMuted),
          ],
        ),
      ),
    );
  }
}
