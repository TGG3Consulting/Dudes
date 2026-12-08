import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../core/providers/package_info_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/admin_provider.dart';
import '../../../../features/booking/domain/booking_provider.dart' show appSettingsProvider;

class AppSettingsScreen extends ConsumerStatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  ConsumerState<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends ConsumerState<AppSettingsScreen> {
  final _maxSpendCtrl = TextEditingController(text: '50');
  final _burnMonthsCtrl = TextEditingController(text: '12');
  final _cancelHoursCtrl = TextEditingController(text: '2');
  final _quietStartCtrl = TextEditingController(text: '22:00');
  final _quietEndCtrl = TextEditingController(text: '10:00');
  String? _settingsId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final data = await Supabase.instance.client
            .from('app_settings')
            .select()
            .maybeSingle();
        if (data != null && mounted) {
          final mins = (data['cancel_before_minutes'] as int?) ?? 120;
          final maxSpend = (data['max_bonus_spend_percent'] as int?) ?? 50;
          final burnMonths = (data['burn_months'] as int?) ?? 12;
          setState(() {
            _settingsId = data['id'] as String?;
            _cancelHoursCtrl.text = (mins / 60).round().toString();
            _maxSpendCtrl.text = maxSpend.toString();
            _burnMonthsCtrl.text = burnMonths.toString();
          });
        }
      } catch (_) {}
    });
  }

  Future<void> _save() async {
    final cancelMins = (int.tryParse(_cancelHoursCtrl.text) ?? 2) * 60;
    final maxSpend = int.tryParse(_maxSpendCtrl.text) ?? 50;
    final burnMonths = int.tryParse(_burnMonthsCtrl.text) ?? 12;
    setState(() => _saving = true);
    try {
      if (_settingsId != null) {
        await Supabase.instance.client.from('app_settings').update({
          'cancel_before_minutes': cancelMins,
          'max_bonus_spend_percent': maxSpend.clamp(1, 100),
          'burn_months': burnMonths.clamp(1, 120),
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', _settingsId!);
      } else {
        final result = await Supabase.instance.client
            .from('app_settings')
            .insert({
              'cancel_before_minutes': cancelMins,
              'max_bonus_spend_percent': maxSpend.clamp(1, 100),
              'burn_months': burnMonths.clamp(1, 120),
            })
            .select()
            .single();
        _settingsId = result['id'] as String?;
      }
      ref.invalidate(appSettingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.settingsSavedSnackbar)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.settingsSaveErrorSnackbar)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _maxSpendCtrl.dispose();
    _burnMonthsCtrl.dispose();
    _cancelHoursCtrl.dispose();
    _quietStartCtrl.dispose();
    _quietEndCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(adminClientsProvider);
    final version = ref.watch(packageInfoProvider).valueOrNull;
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
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.adminSettingsTitle,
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
                // Bonus section
                _SectionHeader(label: context.l10n.settingsSectionBonuses),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      // Rate (readonly)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space4,
                            vertical: AppSpace.space3),
                        decoration: BoxDecoration(
                          border: Border(
                              bottom:
                                  BorderSide(color: context.c.line)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.l10n.bonusRateLabel,
                                      style: AppText.bodySm
                                          .copyWith(color: context.c.ink)),
                                  Text(context.l10n.settingsBonusRateReadonlyNote,
                                      style: AppText.caption.copyWith(
                                          color: context.c.inkMuted)),
                                ],
                              ),
                            ),
                            Text(context.l10n.bonusRateValue,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.inkMuted)),
                          ],
                        ),
                      ),
                      // Max spend — editable
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space4,
                            vertical: AppSpace.space3),
                        decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(color: context.c.line)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.l10n.maxBonusSpendLabel,
                                      style: AppText.bodySm
                                          .copyWith(color: context.c.ink)),
                                  Text(context.l10n.settingsMaxSpendSubtitle,
                                      style: AppText.caption
                                          .copyWith(color: context.c.inkMuted)),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 48,
                              child: TextFormField(
                                controller: _maxSpendCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text('%',
                                style: AppText.bodySm
                                    .copyWith(color: context.c.inkMuted)),
                          ],
                        ),
                      ),
                      // Burn months — editable
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space4,
                            vertical: AppSpace.space3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(context.l10n.settingsBurnLabel,
                                  style: AppText.bodySm
                                      .copyWith(color: context.c.ink)),
                            ),
                            SizedBox(
                              width: 48,
                              child: TextFormField(
                                controller: _burnMonthsCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink),
                              ),
                            ),
                            const SizedBox(width: AppSpace.space2),
                            Text(context.l10n.settingsBurnMonthsUnit,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.inkMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Booking section
                _SectionHeader(label: context.l10n.settingsSectionBooking),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.space4, vertical: AppSpace.space3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(context.l10n.cancelDeadlineLabel,
                              style: AppText.bodySm.copyWith(color: context.c.ink)),
                        ),
                        SizedBox(
                          width: 48,
                          child: TextFormField(
                            controller: _cancelHoursCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: AppText.bodySm.copyWith(color: context.c.ink),
                          ),
                        ),
                        const SizedBox(width: AppSpace.space2),
                        Text(context.l10n.cancelDeadlineUnit, style: AppText.bodySm.copyWith(color: context.c.inkMuted)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Quiet hours
                _SectionHeader(label: context.l10n.settingsSectionQuietHours),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: _SettingsRow(
                    label: context.l10n.quietHoursPushNote,
                    value: '${_quietStartCtrl.text}–${_quietEndCtrl.text}',
                    onTap: () {},
                    isLast: true,
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Documents
                _SectionHeader(label: context.l10n.settingsSectionDocuments),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _NavRow(label: context.l10n.privacyPolicyNavLabel),
                      Container(height: 1, color: context.c.line),
                      _NavRow(label: context.l10n.termsOfUseNavLabel),
                      Container(height: 1, color: context.c.line),
                      _NavRow(
                          label: context.l10n.bonusProgramRulesNavLabel, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Status row
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(context.l10n.appVersionLabel,
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted)),
                          const Spacer(),
                          Text(version == null ? '—' : '${version.version} (${version.buildNumber})',
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted)),
                        ],
                      ),
                      const SizedBox(height: AppSpace.space2),
                      Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 16, color: context.c.success),
                          const SizedBox(width: AppSpace.space2),
                          Expanded(
                            child: Text(context.l10n.altegioConnectedStatus,
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted)),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.space1),
                      Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 16, color: context.c.success),
                          const SizedBox(width: AppSpace.space2),
                          Expanded(
                            child: Text(context.l10n.pushesWorkingStatus,
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted)),
                          ),
                        ],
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
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.l10n.saveSettingsButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label.toUpperCase(),
        style: AppText.caption.copyWith(color: context.c.inkMuted));
  }
}

class _SettingsRow extends StatelessWidget {
  final String label;
  final String? sub;
  final String value;
  final VoidCallback onTap;
  final bool isLast;

  const _SettingsRow({
    required this.label,
    this.sub,
    required this.value,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space4, vertical: AppSpace.space3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppText.bodySm.copyWith(color: context.c.ink)),
                  if (sub != null)
                    Text(sub!,
                        style: AppText.caption
                            .copyWith(color: context.c.inkMuted)),
                ],
              ),
            ),
            Text(value,
                style: AppText.bodySm.copyWith(color: context.c.inkMuted)),
            const SizedBox(width: AppSpace.space1),
            Icon(Icons.chevron_right,
                size: 16, color: context.c.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final String label;
  final bool isLast;
  const _NavRow({required this.label, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space4, vertical: AppSpace.space3),
        child: Row(
          children: [
            Expanded(
                child: Text(label,
                    style: AppText.bodySm.copyWith(color: context.c.ink))),
            Icon(Icons.chevron_right,
                size: 16, color: context.c.inkMuted),
          ],
        ),
      ),
    );
  }
}
