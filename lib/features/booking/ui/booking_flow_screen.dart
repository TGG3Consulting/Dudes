import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/back_navigation.dart';
import '../../locations/domain/location_provider.dart';
import '../domain/booking_models.dart';
import '../domain/booking_provider.dart';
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
  int _rescheduleStep = 0;
  bool _choosingHowToBook = false;

  bool get _isReschedule => widget.rescheduleRecordId != null;

  @override
  void initState() {
    super.initState();
    _choosingHowToBook =
        !_isReschedule && ref.read(bookingProgressProvider) != null;
    if (_choosingHowToBook) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _offerSavedBooking());
    }
  }

  Future<void> _offerSavedBooking() async {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final l10n = context.l10n;
    final resume = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.resumeBookingPrompt),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.startNewBooking),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.resumeBooking),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (resume == null) {
      _close();
      return;
    }
    if (!resume) {
      ref.read(bookingDraftProvider.notifier).state = BookingDraft();
      ref.read(bookingProgressProvider.notifier).state = null;
    }
    setState(() => _choosingHowToBook = false);
  }

  void _setStep(int step) {
    if (_isReschedule) {
      setState(() => _rescheduleStep = step);
    } else {
      final progress = ref.read(bookingProgressProvider.notifier);
      final locationId = progress.state?.locationId;
      if (locationId != null) {
        progress.state = (locationId: locationId, step: step);
      }
    }
  }

  void _close() {
    context
        .popOrGo(widget.rescheduleRecordId == null ? '/home' : '/my-bookings');
  }

  @override
  Widget build(BuildContext context) {
    final branches = ref.watch(locationsProvider);
    final progress = _isReschedule || _choosingHowToBook
        ? null
        : ref.watch(bookingProgressProvider);
    final selectedId =
        _isReschedule ? widget.rescheduleLocationId : progress?.locationId;
    final selectedLocation = branches.valueOrNull
        ?.where(
          (location) =>
              location.id == selectedId && (location.altegioBranchId ?? 0) > 0,
        )
        .firstOrNull;
    final companyId = selectedLocation?.altegioBranchId?.toString();
    final step = companyId == null ? 0 : progress?.step ?? _rescheduleStep;
    final closeButton = IconButton(
      icon: Icon(Icons.close, size: 20, color: context.c.ink),
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      onPressed: _close,
    );

    final Widget leadingIcon = step == 0
        ? closeButton
        : IconButton(
            icon:
                Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
            onPressed: () => _setStep(step - 1),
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
      canPop: step == 0 && Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (step > 0) {
          _setStep(step - 1);
        } else {
          _close();
        }
      },
      child: Scaffold(
        appBar: DudesAppBar(
          leading: leadingIcon,
          titleText: selectedId == null ? l10n.tabBooking : titles[step],
          actions: step == 0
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
              : isReschedule
                  ? null
                  : [closeButton],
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
                          onTap: () {
                            ref.read(bookingDraftProvider.notifier).state =
                                BookingDraft();
                            ref.read(bookingProgressProvider.notifier).state =
                                (locationId: location.id, step: 0);
                          },
                        ),
                    ],
                  );
                },
              )
            : _scopeSteps(IndexedStack(
                key: ValueKey((selectedLocation.id, widget.rescheduleRecordId)),
                index: step,
                children: [
                  ServiceSelectionStep(
                    companyId: companyId,
                    branchName: selectedLocation.name,
                    onNext: () => _setStep(1),
                  ),
                  StaffSelectionStep(
                      companyId: companyId, onNext: () => _setStep(2)),
                  DateTimeStep(companyId: companyId, onNext: () => _setStep(3)),
                  ConfirmStep(
                    companyId: companyId,
                    locationId: selectedLocation.id,
                    locationName: selectedLocation.name,
                    locationAddress: selectedLocation.address,
                    onGoToDateTimeStep: () => _setStep(2),
                    rescheduleRecordId: widget.rescheduleRecordId,
                  ),
                ],
              )),
      ),
    );
  }

  Widget _scopeSteps(Widget child) => _isReschedule
      ? ProviderScope(
          key: ValueKey(widget.rescheduleRecordId),
          overrides: [
            bookingDraftProvider.overrideWith((ref) => BookingDraft())
          ],
          child: child,
        )
      : child;
}
