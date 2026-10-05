import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
          setState(() {
            _settingsId = data['id'] as String?;
            _cancelHoursCtrl.text = (mins / 60).round().toString();
          });
        }
      } catch (_) {}
    });
  }

  Future<void> _save() async {
    final cancelMins = (int.tryParse(_cancelHoursCtrl.text) ?? 2) * 60;
    setState(() => _saving = true);
    try {
      if (_settingsId != null) {
        await Supabase.instance.client.from('app_settings').update({
          'cancel_before_minutes': cancelMins,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', _settingsId!);
      } else {
        final result = await Supabase.instance.client
            .from('app_settings')
            .insert({'cancel_before_minutes': cancelMins})
            .select()
            .single();
        _settingsId = result['id'] as String?;
      }
      ref.invalidate(appSettingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Настройки сохранены')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка сохранения')),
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
    final totalClients = clientsAsync.valueOrNull?.length ?? 0;

    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 2),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text('Admin',
          style: AppText.caption.copyWith(color: context.c.accent)),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('НАСТРОЙКИ',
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
                _SectionHeader(label: 'Бонусы'),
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
                                  Text('Курс балла',
                                      style: AppText.bodySm
                                          .copyWith(color: context.c.ink)),
                                  Text('Справочно, меняется в коде',
                                      style: AppText.caption.copyWith(
                                          color: context.c.inkMuted)),
                                ],
                              ),
                            ),
                            Text('1 балл = 1 ֏',
                                style: AppText.bodySm
                                    .copyWith(color: context.c.inkMuted)),
                          ],
                        ),
                      ),
                      // Max spend
                      _SettingsRow(
                        label: 'Максимум от чека',
                        sub: 'Сколько можно списать за визит',
                        value: '${_maxSpendCtrl.text}%',
                        onTap: () {},
                      ),
                      // Burn
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space4,
                            vertical: AppSpace.space3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('Сгорание',
                                  style: AppText.bodySm
                                      .copyWith(color: context.c.ink)),
                            ),
                            Text('Без визитов ${_burnMonthsCtrl.text} мес',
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
                _SectionHeader(label: 'Запись'),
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
                          child: Text('Отмена/перенос не позже чем за',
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
                        Text('ч', style: AppText.bodySm.copyWith(color: context.c.inkMuted)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Quiet hours
                _SectionHeader(label: 'Тихие часы'),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: _SettingsRow(
                    label: 'Пуши сдвигаются на утро',
                    value: '${_quietStartCtrl.text}–${_quietEndCtrl.text}',
                    onTap: () {},
                    isLast: true,
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Documents
                _SectionHeader(label: 'Документы'),
                const SizedBox(height: AppSpace.space2),
                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _NavRow(label: 'Политика конфиденциальности'),
                      Container(height: 1, color: context.c.line),
                      _NavRow(label: 'Условия использования'),
                      Container(height: 1, color: context.c.line),
                      _NavRow(
                          label: 'Правила бонусной программы', isLast: true),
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
                          Text('Версия приложения',
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted)),
                          const Spacer(),
                          Text('1.0.0 (24)',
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
                          Text('Altegio подключено',
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted)),
                        ],
                      ),
                      const SizedBox(height: AppSpace.space1),
                      Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 16, color: context.c.success),
                          const SizedBox(width: AppSpace.space2),
                          Text('Пуши работают',
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted)),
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
                    : const Text('Сохранить'),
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
