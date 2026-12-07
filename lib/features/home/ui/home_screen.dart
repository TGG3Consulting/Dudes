import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../widgets/theme_toggle_button.dart';
import '../../auth/domain/auth_provider.dart';
import '../../bonuses/domain/bonus_provider.dart';
import '../../bonuses/domain/bonus_models.dart';
import '../../notifications/domain/notification_provider.dart';
import '../../booking/ui/my_bookings_screen.dart';
import '../../booking/domain/salon_time.dart';
import '../../../core/locale/l10n_extension.dart';

// ─── Helpers ──────────────────────────────────────────────────────────────────

String _firstName(String? fullName) {
  if (fullName == null || fullName.trim().isEmpty) return '';
  return fullName.trim().split(' ').first;
}

String _initials(String? name) {
  if (name == null || name.trim().isEmpty) return '?';
  final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts[0][0].toUpperCase();
  return (parts[0][0] + parts[1][0]).toUpperCase();
}

// ─── Skeleton widget ──────────────────────────────────────────────────────────

class _Skeleton extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;
  const _Skeleton({required this.height, this.width, this.radius = AppRadius.radiusLg});

  @override
  Widget build(BuildContext context) {
    final base = context.c.skeleton;
    final highlight = context.c.bgOverlay;
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

// ─── Notification bell ────────────────────────────────────────────────────────

class _NotificationBell extends ConsumerWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);
    final ink = Theme.of(context).brightness == Brightness.dark
        ? context.c.ink
        : context.c.ink;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: context.c.line),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(Icons.notifications_outlined, size: 20, color: ink),
            onPressed: () => context.push('/notifications'),
          ),
        ),
        if (unread > 0)
          Positioned(
            right: 5,
            top: 4,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: context.c.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Badge ────────────────────────────────────────────────────────────────────

class _TierBadge extends StatelessWidget {
  final String label;
  final bool accent;
  const _TierBadge(this.label, {this.accent = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.space2),
      decoration: BoxDecoration(
        color: accent ? context.c.accent : Colors.transparent,
        border: accent
            ? null
            : Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? context.c.lineStrong
                    : context.c.lineStrong,
              ),
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Center(
        child: Text(
          label.toUpperCase(),
          style: AppText.caption.copyWith(
            color: accent
                ? context.c.onAccent
                : Theme.of(context).brightness == Brightness.dark
                    ? context.c.inkMuted
                    : context.c.inkMuted,
            letterSpacing: 0.05 * 11,
            fontWeight: FontWeight.w700,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    );
  }
}

// ─── Home screen ─────────────────────────────────────────────────────────────

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final bonusAsync = ref.watch(userBonusProvider);
    final tierAsync = ref.watch(currentTierProvider);
    final nextTierAsync = ref.watch(nextTierProvider);
    final tiersAsync = ref.watch(loyaltyTiersProvider);
    final bookingsAsync = ref.watch(myBookingsProvider);
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;

    final profile = profileAsync.valueOrNull;
    final firstName = _firstName(profile?['full_name'] as String?);
    final tierData = tierAsync.valueOrNull;
    final nextTier = nextTierAsync.valueOrNull;
    final bonus = bonusAsync.valueOrNull;
    final tiers = tiersAsync.valueOrNull ?? [];

    // Nearest upcoming booking
    final now = DateTime.now();
    final upcomingBookings = bookingsAsync.valueOrNull
            ?.where((b) => b.datetime.isAfter(now))
            .toList()
          ?..sort((a, b) => a.datetime.compareTo(b.datetime));
    final nearest = upcomingBookings?.isNotEmpty == true ? upcomingBookings!.first : null;

    // Loading: if profile or bonus or tier is still loading
    final isLoading = profileAsync.isLoading || bonusAsync.isLoading || tierAsync.isLoading;

    // Date string: "Среда, 4 июня"
    final dateStr = DateFormat('EEEE, d MMMM', 'ru').format(DateTime.now());

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(AppSpace.space14),
        child: Container(
          height: AppSpace.space14,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.space5),
          color: context.c.bgBase,
          child: Row(
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: Image.asset(
                  isDark
                      ? 'assets/images/dudes-logo-white.png'
                      : 'assets/images/dudes-logo-black.png',
                  height: 24,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                ),
              ),
              const Spacer(),
              Flexible(
                fit: FlexFit.loose,
                child: const _NotificationBell(),
              ),
              const SizedBox(width: AppSpace.space3),
              Flexible(
                fit: FlexFit.loose,
                child: const ThemeToggleButton(),
              ),
            ],
          ),
        ),
      ),
      body: isLoading
          ? _buildSkeleton()
          : RefreshIndicator(
              color: context.c.accent,
              onRefresh: () async {
                ref.invalidate(profileProvider);
                ref.invalidate(userBonusProvider);
                ref.invalidate(loyaltyTiersProvider);
                ref.invalidate(myBookingsProvider);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.space5,
                  AppSpace.space4,
                  AppSpace.space5,
                  AppSpace.space8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Date + greeting + tier badge ─────────────────────
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          dateStr.toUpperCase(),
                          style: AppText.caption.copyWith(color: inkMuted),
                        ),
                        const SizedBox(height: AppSpace.space1),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                firstName.isEmpty ? "DUDE'S" : context.l10n.greetingHello(firstName.toUpperCase()),
                                style: AppText.headingMd.copyWith(color: ink),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpace.space2),
                            Flexible(
                              fit: FlexFit.loose,
                              child: tierData != null
                                  ? _TierBadge(tierData.name, accent: tierData.minVisits > 0)
                                  : _TierBadge(context.l10n.defaultTierName, accent: false),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpace.space4),

                    // ── Loyalty card (black/inverse) ─────────────────────
                    _LoyaltyCard(
                      balance: bonus?.balance ?? 0,
                      visitCount: bonus?.visitCount ?? 0,
                      tier: tierData,
                      nextTier: nextTier,
                      tiers: tiers,
                    ),

                    const SizedBox(height: AppSpace.space4),

                    // ── Nearest booking ──────────────────────────────────
                    if (nearest != null) ...[
                      const SizedBox(height: 8), // mt2: доп. отступ к g4
                      Text(
                        context.l10n.homeNearestBookingLabel,
                        style: AppText.caption.copyWith(color: inkMuted),
                      ),
                      const SizedBox(height: AppSpace.space4),
                      _BookingCard(booking: nearest),
                      const SizedBox(height: AppSpace.space4),
                      // btn--primary с иконкой записи (из дизайна B-01 данные)
                      ElevatedButton.icon(
                        onPressed: () => context.push('/booking'),
                        icon: SvgPicture.string(
                          '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
                          '<circle cx="6" cy="18" r="2.5" fill="none" stroke="currentColor" stroke-width="1.5"/>'
                          '<circle cx="6" cy="6" r="2.5" fill="none" stroke="currentColor" stroke-width="1.5"/>'
                          '<path d="M20 4L8.3 15.7M14.6 14.6L20 20M8.3 8.3l3.3 3.3" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>'
                          '</svg>',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(context.c.onAccent, BlendMode.srcIn),
                        ),
                        label: Text(context.l10n.homeBookButton),
                      ),
                    ] else ...[
                      // Empty state
                      _EmptyBookingBlock(onBook: () => context.push('/booking')),
                      const SizedBox(height: AppSpace.space4),
                      _ShopQuickLink(onTap: () => context.go('/shop')),
                    ],

                    if (nearest != null) ...[
                      const SizedBox(height: 24), // g4(16) + mt2(8)
                      _PromoBannersSection(),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.space5,
        AppSpace.space3,
        AppSpace.space5,
        AppSpace.space8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Skeleton(height: 132),
          const SizedBox(height: AppSpace.space4),
          const _Skeleton(height: 12, width: 140, radius: AppRadius.radiusSm),
          const SizedBox(height: AppSpace.space3),
          const _Skeleton(height: 168),
          const SizedBox(height: AppSpace.space4),
          const _Skeleton(height: AppSpace.space14, radius: AppRadius.radiusMd),
          const SizedBox(height: AppSpace.space4),
          const _Skeleton(height: 12, width: 90, radius: AppRadius.radiusSm),
          const SizedBox(height: AppSpace.space3),
          const Row(
            children: [
              Expanded(child: _Skeleton(height: 150, radius: AppRadius.radiusLg)),
              SizedBox(width: AppSpace.space3),
              Expanded(child: _Skeleton(height: 150, radius: AppRadius.radiusLg)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Loyalty card ─────────────────────────────────────────────────────────────

class _LoyaltyCard extends StatelessWidget {
  final double balance;
  final int visitCount;
  final LoyaltyTier? tier;
  final LoyaltyTier? nextTier;
  final List<LoyaltyTier> tiers;

  const _LoyaltyCard({
    required this.balance,
    required this.visitCount,
    required this.tier,
    required this.nextTier,
    required this.tiers,
  });

  double _progress() {
    if (tier == null || nextTier == null) return 0;
    final current = tier!.minVisits;
    final next = nextTier!.minVisits;
    if (next <= current) return 1;
    return ((visitCount - current) / (next - current)).clamp(0.0, 1.0);
  }

  String _progressText(BuildContext context) {
    if (nextTier == null) return context.l10n.homeLoyaltyMaxLevel;
    if (tier == null) {
      return context.l10n.homeLoyaltyFirstVisit;
    }
    return context.l10n.loyaltyProgressText(visitCount, nextTier!.minVisits, nextTier!.name);
  }

  @override
  Widget build(BuildContext context) {
    final percent = tier?.bonusPercent ?? 5;
    final balanceInt = balance.toInt();

    return Container(
      padding: EdgeInsets.all(AppSpace.space4),
      decoration: BoxDecoration(
        color: context.c.bgInverse,
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.homeLoyaltyCardLabel,
                      style: AppText.caption.copyWith(
                        color: (context.c.inkInverse)
                            .withAlpha(166),
                      ),
                    ),
                    SizedBox(height: AppSpace.space1),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            _formatNumber(balanceInt),
                            style: AppText.amountXl.copyWith(
                              fontSize: 30,
                              height: 34 / 30,
                              color: context.c.inkInverse,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: AppSpace.space2),
                        Flexible(
                          child: Text(
                            '= $balanceInt ֏',
                            style: AppText.bodySm.copyWith(
                              color: (context.c.inkInverse)
                                  .withAlpha(166),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Flexible(
                fit: FlexFit.loose,
                child: _AccentBadge(context.l10n.homeBonusPercent(percent.toInt())),
              ),
            ],
          ),
          // Progress bar
          const SizedBox(height: AppSpace.space4),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.radiusPill),
            child: SizedBox(
              height: 8,
              child: LayoutBuilder(
                builder: (ctx, constraints) => Stack(
                  children: [
                    Container(
                      width: constraints.maxWidth,
                      color: context.c.inkInverse.withAlpha(40),
                    ),
                    FractionallySizedBox(
                      widthFactor: (_progress()).clamp(0.0, 1.0),
                      child: Container(color: context.c.accent),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: AppSpace.space2),
          Text(
            _progressText(context),
            style: AppText.bodySm.copyWith(
              color: (context.c.inkInverse)
                  .withAlpha(191),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatNumber(int n) {
    final f = NumberFormat('#,##0', 'ru');
    return f.format(n).replaceAll(',', ' ');
  }
}

// ─── Accent badge ─────────────────────────────────────────────────────────────

class _AccentBadge extends StatelessWidget {
  final String label;
  const _AccentBadge(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.space2),
      decoration: BoxDecoration(
        color: context.c.accent,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Center(
        child: Text(
          label.toUpperCase(),
          style: AppText.caption.copyWith(
            color: context.c.onAccent,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.05 * 11,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    );
  }
}

// ─── Booking card ─────────────────────────────────────────────────────────────

class _BookingCard extends StatelessWidget {
  final AltegioRecord booking;
  const _BookingCard({required this.booking});

  String _dateLabel(BuildContext context, DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final bookingDay = DateTime(dt.year, dt.month, dt.day);
    final diff = bookingDay.difference(today).inDays;
    if (diff == 0) return context.l10n.homeBookingDateToday(DateFormat('d MMMM', 'ru').format(dt));
    if (diff == 1) return context.l10n.homeBookingDateTomorrow(DateFormat('d MMMM', 'ru').format(dt));
    return DateFormat('EEEE, d MMMM', 'ru').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final dt = salonWallTime(booking.datetime);
    final timeStr = DateFormat('HH:mm').format(dt);
    final service = booking.serviceName ?? context.l10n.homeServiceFallback;
    final staff = booking.staffName;
    final initials = staff != null ? _initials(staff) : '?';

    return Container(
      padding: EdgeInsets.all(AppSpace.space4),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        border: Border.all(color: context.c.accent),
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dateLabel(context, dt).toUpperCase(),
                      style: AppText.caption.copyWith(
                        color: context.c.accentInk,
                      ),
                    ),
                    SizedBox(height: AppSpace.space1),
                    Text(
                      timeStr,
                      style: AppText.amountXl.copyWith(
                        fontSize: 28,
                        height: 32 / 28,
                        color: context.c.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpace.space1),
                    Text(
                      service,
                      style: AppText.bodyLg.copyWith(color: context.c.ink),
                    ),
                    if (staff != null) ...[
                      const SizedBox(height: AppSpace.space1),
                      Text(
                        staff,
                        style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: AppSpace.space3),
              // Avatar
              Flexible(
                fit: FlexFit.loose,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: context.c.accent),
                    color: context.c.bgOverlay,
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: AppText.headingMd.copyWith(
                        color: context.c.accentInk,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpace.space4),
          // btn--ghost btn--sm btn--wide: 40px, 13px, full-width
          OutlinedButton(
            onPressed: () => context.push('/my-bookings/${booking.id}'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, AppSpace.space10),
              textStyle: AppText.bodySm.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 13.0 * 0.04,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.space4),
            ),
            child: Text(context.l10n.homeBookingDetailsButton),
          ),
        ],
      ),
    );
  }
}

// ─── Empty booking state ──────────────────────────────────────────────────────

class _EmptyBookingBlock extends StatelessWidget {
  final VoidCallback onBook;
  const _EmptyBookingBlock({required this.onBook});

  // Точный SVG из дизайна B-01 .empty__mark ic ic--28
  static const _calSvg =
      '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
      '<rect x="3" y="5" width="18" height="16" rx="3" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '<path d="M8 3v4M16 3v4M3 10h18" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '</svg>';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 8),
      child: Column(
        children: [
          // empty__mark: 76×76, 1px dashed border lineStrong, icon inkFaint 28px
          FittedBox(
            fit: BoxFit.scaleDown,
            child: CustomPaint(
              painter: _DashedCirclePainter(color: context.c.lineStrong),
              child: SizedBox(
                width: 76,
                height: 76,
                child: Center(
                  child: SvgPicture.string(
                    _calSvg,
                    width: 28,
                    height: 28,
                    colorFilter: ColorFilter.mode(context.c.inkFaint, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.space4),
          Text(
            context.l10n.homeEmptyBookingHeading,
            style: AppText.bodyLg.copyWith(color: context.c.ink),
          ),
          const SizedBox(height: AppSpace.space2),
          Text(
            context.l10n.homeEmptyBookingBody,
            textAlign: TextAlign.center,
            style: AppText.bodySm.copyWith(color: context.c.inkMuted),
          ),
          const SizedBox(height: AppSpace.space4),
          // btn--primary btn--sm: height 40px, auto width, padding 0 16px, 13px/w700
          ElevatedButton(
            onPressed: onBook,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle: AppText.label.copyWith(fontSize: 13),
            ),
            child: Text(context.l10n.homeBookButton),
          ),
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  const _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final radius = size.width / 2 - 0.5;
    final center = Offset(size.width / 2, size.height / 2);
    final path = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    var distance = 0.0;
    for (final pm in path.computeMetrics()) {
      while (distance < pm.length) {
        canvas.drawPath(pm.extractPath(distance, distance + dashWidth), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedRectPainter({required this.color, this.radius = 20});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    var distance = 0.0;
    for (final pm in path.computeMetrics()) {
      while (distance < pm.length) {
        canvas.drawPath(pm.extractPath(distance, distance + dashWidth), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRectPainter old) =>
      old.color != color || old.radius != radius;
}

// ─── Shop quick link ──────────────────────────────────────────────────────────

class _ShopQuickLink extends StatelessWidget {
  final VoidCallback onTap;
  const _ShopQuickLink({required this.onTap});

  // Иконка магазина из дизайна (.tile внутри card--dash)
  static const _bagSvg =
      '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M5 8h14l-1.2 11.2a1.5 1.5 0 01-1.5 1.3H7.7a1.5 1.5 0 01-1.5-1.3z" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '<path d="M9 8V6a3 3 0 016 0v2" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '</svg>';

  // Шеврон вправо (.ic 20px)
  static const _chevronSvg =
      '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M9 5l7 7-7 7" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '</svg>';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        // card--dash: border-style dashed, background none
        painter: _DashedRectPainter(
          color: context.c.line,
          radius: AppRadius.radiusLg,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.space4),
          child: Row(
            children: [
              // .tile: 44×44, bgOverlay, border: 1px line, radius-sm
              Flexible(
                fit: FlexFit.loose,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.c.bgOverlay,
                    borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Center(
                    child: SvgPicture.string(
                      _bagSvg,
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(context.c.inkMuted, BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // .p--s: 15px/w600
                    Text(
                      context.l10n.homeShopLinkTitle,
                      style: AppText.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.c.ink,
                      ),
                    ),
                    // .c muted: 13px/w500/inkMuted
                    Text(
                      context.l10n.homeShopLinkSubtitle,
                      style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                    ),
                  ],
                ),
              ),
              SvgPicture.string(
                _chevronSvg,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(context.c.inkMuted, BlendMode.srcIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Promo banners ────────────────────────────────────────────────────────────

class _PromoBannersSection extends StatelessWidget {
  const _PromoBannersSection();

  @override
  Widget build(BuildContext context) {
    final inkMuted = context.c.inkMuted;
    final accentInk = context.c.accentInk;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.homePromoSectionLabel,
                style: AppText.caption.copyWith(color: inkMuted),
              ),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                context.l10n.homePromoSeeAll,
                style: AppText.bodySm.copyWith(
                  color: accentInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.space4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _PromoCard(
                title: context.l10n.promoCard1Title,
                subtitle: context.l10n.promoCard1Subtitle,
              ),
              const SizedBox(width: AppSpace.space3),
              _PromoCard(
                title: context.l10n.promoCard2Title,
                subtitle: context.l10n.promoCard2Subtitle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PromoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  const _PromoCard({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        border: Border.all(
          color: context.c.line,
        ),
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image placeholder
          Container(
            height: 84,
            color: context.c.bgOverlay,
            child: Icon(
              Icons.image_outlined,
              size: 28,
              color: context.c.inkFaint,
            ),
          ),
          Container(
            height: 1,
            color: context.c.line,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.c.ink,
                  ),
                ),
                SizedBox(height: AppSpace.space1),
                Text(
                  subtitle,
                  style: AppText.bodySm.copyWith(
                    color: context.c.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
