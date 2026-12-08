import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../domain/booking_models.dart';
import '../../domain/booking_provider.dart';
import 'booking_widgets.dart';
import '../../../../core/locale/l10n_extension.dart';

class ServiceSelectionStep extends ConsumerStatefulWidget {
  final String companyId;
  final String branchName;
  final VoidCallback onNext;

  const ServiceSelectionStep({
    super.key,
    required this.companyId,
    required this.branchName,
    required this.onNext,
  });

  @override
  ConsumerState<ServiceSelectionStep> createState() =>
      _ServiceSelectionStepState();
}

class _ServiceSelectionStepState extends ConsumerState<ServiceSelectionStep> {
  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final filter = draft.serviceFilter;
    final servicesAsync = ref.watch(altegioServicesProvider(widget.companyId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final line = context.c.line;

    return servicesAsync.when(
      skipLoadingOnRefresh: false,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) {
        if (err
            case FunctionException(
              details: {'error': 'location_not_found' || 'altegio_unavailable'},
            )) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.space5),
              child: Text(
                context.l10n.bookingBranchUnavailable,
                textAlign: TextAlign.center,
                style: AppText.bodyMd.copyWith(color: ink),
              ),
            ),
          );
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 48, color: inkMuted),
              const SizedBox(height: AppSpace.space3),
              Text(context.l10n.failedToLoadServices,
                  style: AppText.bodyMd.copyWith(color: ink)),
              const SizedBox(height: AppSpace.space2),
              ElevatedButton(
                onPressed: () =>
                    ref.invalidate(altegioServicesProvider(widget.companyId)),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        );
      },
      data: (categories) {
        // Flatten all services for filter
        final allServices = categories.expand((c) => c.services).toList();
        final categoryNames = ['', ...categories.map((c) => c.name)];

        final filteredServices = filter.isEmpty
            ? allServices
            : categories
                .where((c) => c.name == filter)
                .expand((c) => c.services)
                .toList();

        final selectedService = draft.selectedService;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Steps dots + subtitle
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpace.space5, AppSpace.space3, AppSpace.space5, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookingStepDots(current: 0, total: 3),
                  const SizedBox(height: AppSpace.space2),
                  Text(
                    context.l10n.step1Subtitle(widget.branchName),
                    style: AppText.bodySm.copyWith(color: inkMuted),
                  ),
                  const SizedBox(height: AppSpace.space4),
                ],
              ),
            ),

            // Chips filter — horizontal scroll
            SizedBox(
              height: (MediaQuery.textScalerOf(context).scale(AppText.bodySm.fontSize!) *
                      AppText.bodySm.height! + AppSpace.space4)
                  .clamp(36.0, double.infinity),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpace.space5),
                itemCount: categoryNames.length,
                separatorBuilder: (_, __) => SizedBox(width: AppSpace.space2),
                itemBuilder: (context, i) {
                  final name = categoryNames[i];
                  final isOn = filter == name;
                  final displayName =
                      i == 0 ? context.l10n.filterChipAll : name;
                  return GestureDetector(
                    onTap: () => setState(() => draft.serviceFilter = name),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isOn ? context.c.accent : Colors.transparent,
                        border: Border.all(
                          color: isOn ? context.c.accent : line,
                        ),
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusPill),
                      ),
                      child: Text(
                        displayName,
                        style: AppText.bodySm.copyWith(
                          color: isOn ? context.c.onAccent : inkMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: AppSpace.space4),

            // Services list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSpace.space5, 0, AppSpace.space5, AppSpace.space8),
                itemCount: filteredServices.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpace.space3),
                itemBuilder: (context, i) {
                  final svc = filteredServices[i];
                  final isSelected =
                      selectedService?.altegioId == svc.altegioId;
                  return _ServiceCard(
                    service: svc,
                    isSelected: isSelected,
                    isDark: isDark,
                    onTap: () {
                      if (draft.selectedService?.altegioId != svc.altegioId) {
                        draft.selectedService = svc;
                        draft.selectedStaff = null;
                        draft.clearSlot();
                      }
                      widget.onNext();
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.service,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgRaised = context.c.bgRaised;
    final accentWash = context.c.accentWash;
    final line = context.c.line;

    final bgColor = isSelected ? accentWash : bgRaised;
    final borderColor = isSelected ? context.c.accent : line;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppSpace.space4),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon tile
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected ? context.c.accent : (context.c.bgOverlay),
                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              ),
              child: Icon(
                Icons.content_cut,
                size: 20,
                color: isSelected ? context.c.onAccent : inkMuted,
              ),
            ),
            const SizedBox(width: AppSpace.space3),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.name,
                      style: AppText.bodyMd
                          .copyWith(color: ink, fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpace.space1),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.space3,
                    runSpacing: AppSpace.space1,
                    children: [
                      Text(
                        context.l10n.durationMinutesValue(service.durationMinutes),
                        style: AppText.tabular.copyWith(color: inkMuted),
                      ),
                      Text(
                        '${service.price.toInt()} ֏',
                        style: AppText.amountMd.copyWith(color: ink),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: AppSpace.space2),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: context.c.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, size: 12, color: context.c.onAccent),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
