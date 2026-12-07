import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../domain/booking_provider.dart';
import 'booking_widgets.dart';
import '../../../../core/locale/l10n_extension.dart';

class StaffSelectionStep extends ConsumerWidget {
  final String companyId;
  final VoidCallback onNext;

  const StaffSelectionStep({
    super.key,
    required this.companyId,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(bookingDraftProvider);
    final service = draft.selectedService;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;

    if (service == null) {
      return Center(
          child: Text(context.l10n.selectServiceFirst,
              style: AppText.bodyMd.copyWith(color: inkMuted)));
    }

    final staffAsync = ref.watch(
      altegioStaffProvider(
          StaffParams(companyId: companyId, serviceId: service.altegioId)),
    );

    final subtitle =
        context.l10n.step2SubtitleTemplate(service.name, service.durationMinutes);

    return staffAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 48, color: inkMuted),
            const SizedBox(height: AppSpace.space3),
            Text(context.l10n.failedToLoadBarbers,
                style: AppText.bodyMd.copyWith(color: ink)),
            const SizedBox(height: AppSpace.space2),
            ElevatedButton(
              onPressed: () => ref.refresh(altegioStaffProvider(
                  StaffParams(companyId: companyId, serviceId: service.altegioId))),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
      data: (staffList) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Steps + subtitle
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpace.space5, AppSpace.space3, AppSpace.space5, AppSpace.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookingStepDots(current: 1, total: 3),
                  const SizedBox(height: AppSpace.space2),
                  Text(subtitle,
                      style: AppText.bodySm.copyWith(color: inkMuted)),
                ],
              ),
            ),

            // Staff list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpace.space5, 0, AppSpace.space5, AppSpace.space8),
                children: [
                  ...staffList.map((staff) {
                    final isSelected =
                        draft.selectedStaff?.altegioId == staff.altegioId;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.space3),
                      child: _StaffCard(
                        name: staff.name,
                        specialization: staff.specialization,
                        nextSlot: null,
                        avatarUrl: staff.avatarUrl,
                        initials: staff.initials,
                        isSelected: isSelected,
                        isDark: isDark,
                        onTap: () {
                          if (draft.selectedStaff?.altegioId != staff.altegioId) {
                            draft.selectedStaff = staff;
                            draft.clearSlot();
                          }
                          onNext();
                        },
                      ),
                    );
                  }),
                  // Any barber — dashed card
                  _AnyBarberCard(
                    isDark: isDark,
                    onTap: () {
                      if (draft.selectedStaff != null) {
                        draft.selectedStaff = null;
                        draft.clearSlot();
                      }
                      onNext();
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StaffCard extends StatelessWidget {
  final String name;
  final String? specialization;
  final String? nextSlot;
  final String? avatarUrl;
  final String initials;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _StaffCard({
    required this.name,
    required this.initials,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
    this.specialization,
    this.nextSlot,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgRaised = context.c.bgRaised;
    final accentWash =
        context.c.accentWash;
    final line = context.c.line;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppSpace.space4),
        decoration: BoxDecoration(
          color: isSelected ? accentWash : bgRaised,
          border: Border.all(color: isSelected ? context.c.accent : line),
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        ),
        child: Row(
          children: [
            // Avatar 64px
            _Avatar(
                url: avatarUrl, initials: initials, size: 64, isDark: isDark),
            const SizedBox(width: AppSpace.space3),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: AppText.bodyMd
                          .copyWith(color: ink, fontWeight: FontWeight.w600)),
                  if (specialization != null) ...[
                    const SizedBox(height: 2),
                    Text(specialization!,
                        style:
                            AppText.bodySm.copyWith(color: inkMuted)),
                  ],
                  if (nextSlot != null) ...[
                    SizedBox(height: AppSpace.space1),
                    Text(
                      context.l10n.nextAvailableSlot(nextSlot!),
                      style: AppText.bodySm.copyWith(
                        color: context.c.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: context.c.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check,
                    size: 12, color: context.c.onAccent),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnyBarberCard extends StatelessWidget {
  final bool isDark;
  final VoidCallback onTap;

  const _AnyBarberCard({required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final line = context.c.line;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.space4),
        decoration: BoxDecoration(
          border: Border.all(color: line, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                border: Border.all(color: line, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
              ),
              child: Icon(Icons.person_outline, size: 28, color: inkMuted),
            ),
            const SizedBox(width: AppSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.anyAvailableStaff,
                    style: AppText.bodyMd
                        .copyWith(color: ink, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.anyStaffSubtitle,
                    style: AppText.bodySm.copyWith(color: inkMuted),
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

class _Avatar extends StatelessWidget {
  final String? url;
  final String initials;
  final double size;
  final bool isDark;

  const _Avatar({
    required this.url,
    required this.initials,
    required this.size,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (url != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: CachedNetworkImage(
          imageUrl: url!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) =>
              _InitialsAvatar(initials: initials, size: size, isDark: isDark),
        ),
      );
    }
    return _InitialsAvatar(initials: initials, size: size, isDark: isDark);
  }
}

class _InitialsAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final bool isDark;

  const _InitialsAvatar(
      {required this.initials, required this.size, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bgOverlay =
        context.c.bgOverlay;
    final inkMuted =
        context.c.inkMuted;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgOverlay,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppText.bodyMd.copyWith(
          color: inkMuted,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
