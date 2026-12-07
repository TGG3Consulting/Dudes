import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/back_navigation.dart';
import '../../locations/domain/location_provider.dart';
import 'steps/service_selection_step.dart';
import 'steps/staff_selection_step.dart';
import 'steps/date_time_step.dart';
import 'steps/confirm_step.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../core/locale/l10n_extension.dart';

class BookingFlowScreen extends ConsumerStatefulWidget {
  final int? rescheduleRecordId;
  final String? rescheduleLocationId;

  const BookingFlowScreen({
    super.key,
    this.rescheduleRecordId,
    this.rescheduleLocationId,
  });

  @override
  ConsumerState<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  int _step = 0;

  void _nextStep() {
    if (_step < 3) setState(() => _step++);
  }

  void _prevStep() {
    setState(() => _step--);
  }

  void _close() {
    context
        .popOrGo(widget.rescheduleRecordId == null ? '/home' : '/my-bookings');
  }

  @override
  Widget build(BuildContext context) {
    final branches = ref.watch(locationsProvider);
    final selectedId = widget.rescheduleRecordId == null
        ? ref.watch(selectedLocationProvider)?.id
        : widget.rescheduleLocationId;
    final selectedLocation = branches.valueOrNull
        ?.where(
          (location) =>
              location.id == selectedId && (location.altegioBranchId ?? 0) > 0,
        )
        .firstOrNull;
    final companyId = selectedLocation?.altegioBranchId?.toString();

    // D-01: X (close), D-02/03/04: back (<)
    final Widget leadingIcon = _step == 0
        ? IconButton(
            icon: Icon(Icons.close, size: 20, color: context.c.ink),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: _close,
          )
        : IconButton(
            icon:
                Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
            onPressed: _prevStep,
          );

    final isReschedule = widget.rescheduleRecordId != null;
    final l10n = context.l10n;
    final titles = isReschedule
        ? [
            l10n.stepTitleService,
            l10n.stepTitleBarber,
            l10n.stepTitleTime,
            l10n.stepTitleReschedule
          ]
        : [
            l10n.stepTitleService,
            l10n.stepTitleBarber,
            l10n.stepTitleTime,
            l10n.stepTitleConfirm
          ];

    return PopScope<void>(
      canPop: _step == 0 && Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_step > 0) {
          _prevStep();
        } else {
          _close();
        }
      },
      child: Scaffold(
        appBar: DudesAppBar(
          leading: leadingIcon,
          titleText: titles[_step],
          actions: _step == 0
              ? [
                  Image.asset(
                    Theme.of(context).brightness == Brightness.dark
                        ? 'assets/images/dudes-logo-white.png'
                        : 'assets/images/dudes-logo-black.png',
                    height: 18,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                  const SizedBox(width: AppSpace.space2),
                ]
              : null,
        ),
        body: companyId == null || selectedLocation == null
            ? branches.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(locationsProvider),
                    child: Text(l10n.locationPickerRetryButton),
                  ),
                ),
                data: (locations) {
                  final available = locations
                      .where((location) => (location.altegioBranchId ?? 0) > 0)
                      .toList();
                  if (isReschedule || available.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.space5),
                        child: Text(
                          l10n.bookingBranchUnavailable,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(AppSpace.space5),
                    children: [
                      Text(l10n.chooseBookingBranch),
                      for (final location in available)
                        ListTile(
                          title: Text(location.name),
                          subtitle: Text(location.address),
                          onTap: () => ref
                              .read(selectedLocationProvider.notifier)
                              .state = location,
                        ),
                    ],
                  );
                },
              )
            : IndexedStack(
                index: _step,
                children: [
                  ServiceSelectionStep(
                    companyId: companyId,
                    branchName: selectedLocation.name,
                    onNext: _nextStep,
                  ),
                  StaffSelectionStep(companyId: companyId, onNext: _nextStep),
                  DateTimeStep(companyId: companyId, onNext: _nextStep),
                  ConfirmStep(
                    companyId: companyId,
                    locationId: selectedLocation.id,
                    onGoToDateTimeStep: () => setState(() => _step = 2),
                    rescheduleRecordId: widget.rescheduleRecordId,
                  ),
                ],
              ),
      ),
    );
  }
}
