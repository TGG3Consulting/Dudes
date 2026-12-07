import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/back_navigation.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../domain/admin_provider.dart';

class LocationFormScreen extends ConsumerStatefulWidget {
  final String? locationId;
  const LocationFormScreen({super.key, this.locationId});

  @override
  ConsumerState<LocationFormScreen> createState() =>
      _LocationFormScreenState();
}

class _LocationFormScreenState extends ConsumerState<LocationFormScreen> {
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl =
      TextEditingController(text: '+374 10 54 21 90');
  final _altegioCtrl = TextEditingController(text: '342118');
  bool _isActive = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _nameCtrl.text = context.l10n.locationNamePushkin;
      _addressCtrl.text = context.l10n.locationAddressPushkin;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _altegioCtrl.dispose();
    super.dispose();
  }

  void _showDeleteDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.c.bgRaised,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.radiusLg)),
        title: Text(ctx.l10n.deleteLocationDialogTitle,
            style: AppText.headingSm.copyWith(color: ctx.c.ink)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ctx.l10n.locationDeleteConfirmContent(_nameCtrl.text),
              style: AppText.bodySm.copyWith(color: ctx.c.inkMuted),
            ),
            const SizedBox(height: AppSpace.space3),
            Container(
              padding: const EdgeInsets.all(AppSpace.space3),
              decoration: BoxDecoration(
                color: ctx.c.errorWash,
                borderRadius:
                    BorderRadius.circular(AppRadius.radiusMd),
                border: Border.all(color: ctx.c.error),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_outlined,
                      size: 16, color: ctx.c.error),
                  const SizedBox(width: AppSpace.space2),
                  Expanded(
                    child: Text(
                      ctx.l10n.locationActiveOrdersWarning(3),
                      style: AppText.caption
                          .copyWith(color: ctx.c.error),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.l10n.cancelButton,
                style: AppText.bodySm
                    .copyWith(color: ctx.c.inkMuted)),
          ),
          TextButton(
            onPressed: null,
            child: Text(ctx.l10n.deleteButton,
                style: AppText.bodySm
                    .copyWith(color: ctx.c.error.withOpacity(0.4))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(fallbackLocation: '/admin/locations'),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.locationFormTitle,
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
                // Main fields card
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _FieldRow(
                        label: context.l10n.locationFieldName,
                        controller: _nameCtrl,
                        hasFocus: true,
                      ),
                      Container(height: 1, color: context.c.line),
                      _FieldRow(
                        label: context.l10n.locationFieldAddress,
                        controller: _addressCtrl,
                      ),
                      Container(height: 1, color: context.c.line),
                      _FieldRow(
                        label: context.l10n.locationFieldPhone,
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Altegio ID card
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _FieldRow(
                        label: 'Altegio Company ID',
                        controller: _altegioCtrl,
                        keyboardType: TextInputType.number,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space2),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space2),
                  child: Text(
                    context.l10n.altegioIdFieldHint,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Working hours
                Text(context.l10n.workingHoursLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Builder(builder: (context) {
                    final workingHours = [
                      _WorkDay(days: context.l10n.workdaysMondayFriday, hours: '10:00–21:00'),
                      _WorkDay(days: context.l10n.workdaySaturday, hours: '10:00–20:00'),
                      _WorkDay(days: context.l10n.workdaySunday, hours: '11:00–18:00'),
                    ];
                    return Column(
                    children: workingHours
                        .asMap()
                        .entries
                        .map((e) => Column(
                              children: [
                                if (e.key > 0)
                                  Container(
                                      height: 1,
                                      color: context.c.line),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpace.space4,
                                      vertical: AppSpace.space3),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 52,
                                        child: Text(e.value.days,
                                            style: AppText.caption.copyWith(
                                                color:
                                                    context.c.inkMuted)),
                                      ),
                                      Expanded(
                                        child: Text(e.value.hours,
                                            style: AppText.bodySm.copyWith(
                                                color: context.c.ink)),
                                      ),
                                      Icon(Icons.edit_outlined,
                                          size: 16,
                                          color: context.c.inkFaint),
                                    ],
                                  ),
                                ),
                              ],
                            ))
                        .toList(),
                  );
                  }),
                ),
                const SizedBox(height: AppSpace.space4),

                // Photo placeholder
                Text(context.l10n.locationPhotoLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),
                Row(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: context.c.bgRaised,
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(color: context.c.line),
                      ),
                      child: Center(
                        child: Icon(Icons.store_outlined,
                            size: 24, color: context.c.inkMuted),
                      ),
                    ),
                    const SizedBox(width: AppSpace.space2),
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: context.c.bgRaised,
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(color: context.c.line),
                      ),
                      child: Center(
                        child: Icon(Icons.add,
                            size: 24, color: context.c.inkMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.space4),

                // Active toggle
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(context.l10n.locationActiveToggle,
                            style: AppText.bodySm
                                .copyWith(color: context.c.ink)),
                      ),
                      Switch(
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        activeColor: context.c.accent,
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.popOrGo('/admin/locations'),
                    child: Text(context.l10n.saveLocationButton),
                  ),
                ),
                if (widget.locationId != null) ...[
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _showDeleteDialog,
                      icon: Icon(Icons.delete_outline,
                          size: 16, color: context.c.error),
                      label: Text(context.l10n.deleteLocationButton,
                          style: AppText.bodySm
                              .copyWith(color: context.c.error)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool hasFocus;
  final bool isLast;

  const _FieldRow({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.hasFocus = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style:
                    AppText.caption.copyWith(color: context.c.inkMuted)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              autofocus: hasFocus,
              style: AppText.bodyMd.copyWith(color: context.c.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpace.space2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkDay {
  final String days;
  final String hours;
  const _WorkDay({required this.days, required this.hours});
}
