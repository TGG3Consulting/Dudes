import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../locations/domain/location_provider.dart';
import 'steps/service_selection_step.dart';
import 'steps/staff_selection_step.dart';
import 'steps/date_time_step.dart';
import 'steps/confirm_step.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../core/locale/l10n_extension.dart';

class BookingFlowScreen extends ConsumerStatefulWidget {
  final int? rescheduleRecordId;

  const BookingFlowScreen({super.key, this.rescheduleRecordId});

  @override
  ConsumerState<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  int _step = 0;

  void _nextStep() {
    if (_step < 3) setState(() => _step++);
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedLocation = ref.watch(selectedLocationProvider);
    final companyId =
        selectedLocation?.altegioBranchId?.toString() ?? '40432';

    // D-01: X (close), D-02/03/04: back (<)
    final Widget leadingIcon = _step == 0
        ? IconButton(
            icon: Icon(Icons.close, size: 20, color: context.c.ink),
            onPressed: () => context.pop(),
          )
        : IconButton(
            icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
            onPressed: _prevStep,
          );

    final isReschedule = widget.rescheduleRecordId != null;
    final l10n = context.l10n;
    final titles = isReschedule
        ? [l10n.stepTitleService, l10n.stepTitleBarber, l10n.stepTitleTime, l10n.stepTitleReschedule]
        : [l10n.stepTitleService, l10n.stepTitleBarber, l10n.stepTitleTime, l10n.stepTitleConfirm];

    return Scaffold(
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
      body: IndexedStack(
        index: _step,
        children: [
          ServiceSelectionStep(companyId: companyId, onNext: _nextStep),
          StaffSelectionStep(companyId: companyId, onNext: _nextStep),
          DateTimeStep(companyId: companyId, onNext: _nextStep),
          ConfirmStep(
            companyId: companyId,
            locationId: selectedLocation?.id,
            onGoToDateTimeStep: () => setState(() => _step = 2),
            rescheduleRecordId: widget.rescheduleRecordId,
          ),
        ],
      ),
    );
  }
}
