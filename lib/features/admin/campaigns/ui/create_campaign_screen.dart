import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../domain/admin_provider.dart';

class CreateCampaignScreen extends ConsumerStatefulWidget {
  const CreateCampaignScreen({super.key});

  @override
  ConsumerState<CreateCampaignScreen> createState() =>
      _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends ConsumerState<CreateCampaignScreen> {
  int _step = 0;
  int _langIdx = 1;

  final _nameCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  bool _scheduleEnabled = true;
  String _scheduleDate = '';
  String _scheduleTime = '11:00';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(adminClientsProvider);
    final totalClients = clientsAsync.valueOrNull?.length ?? 0;
    final langs = [context.l10n.langTabHay, context.l10n.langTabRus, context.l10n.langTabEng];
    final audienceFilters = [
      _Filter(label: context.l10n.filterLangApp, value: context.l10n.campaignFilterLangValue),
      _Filter(label: context.l10n.filterLoyaltyLevel, value: '${context.l10n.tierRegular}, ${context.l10n.tierHandsome}, VIP'),
      _Filter(label: context.l10n.filterBonusBalance, value: 'от 500 до ∞'),
      _Filter(label: context.l10n.filterTotalVisits, value: 'от 3'),
      _Filter(label: context.l10n.filterAge, value: '18–45'),
      _Filter(label: context.l10n.filterNotVisitedFor, value: '60 ${context.l10n.unitDays}'),
    ];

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
            Text(context.l10n.createCampaignTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.space5, vertical: AppSpace.space3),
            child: Row(
              children: [
                Text(context.l10n.campaignStepIndicator(_step + 1),
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted)),
                const SizedBox(width: AppSpace.space3),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.c.line,
                      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: (_step + 1) / 2,
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.c.accent,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusPill),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _step == 0 ? _buildStep1(context) : _buildStep2(context, audienceFilters),
          ),
          _buildDock(context),
        ],
      ),
    );
  }

  Widget _buildStep1(BuildContext context) {
    final titleLen = _titleCtrl.text.length;
    final bodyLen = _bodyCtrl.text.length;

    return ListView(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space5, vertical: AppSpace.space4),
      children: [
        Text(context.l10n.campaignStep1Header,
            style: AppText.caption.copyWith(color: context.c.inkMuted)),
        const SizedBox(height: AppSpace.space4),

        // Campaign name
        Text(context.l10n.campaignInternalNameLabel,
            style: AppText.caption.copyWith(color: context.c.inkMuted)),
        const SizedBox(height: AppSpace.space2),
        Container(
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.accent),
          ),
          child: TextField(
            controller: _nameCtrl,
            style: AppText.bodyMd.copyWith(color: context.c.ink),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space4, vertical: AppSpace.space3),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.space4),

        // Lang tab
        Container(
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.line),
          ),
          padding: const EdgeInsets.all(AppSpace.space1),
          child: Row(
            children: langs.asMap().entries.map((e) {
              final isOn = _langIdx == e.key;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _langIdx = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpace.space2),
                    decoration: BoxDecoration(
                      color:
                          isOn ? context.c.bgBase : context.c.bgRaised,
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusSm),
                      border: isOn
                          ? Border.all(color: context.c.line)
                          : null,
                    ),
                    child: Center(
                      child: Text(e.value,
                          style: AppText.caption.copyWith(
                            color: isOn
                                ? context.c.ink
                                : context.c.inkMuted,
                          )),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpace.space4),

        // Title field with counter
        Row(
          children: [
            Expanded(
                child: Text(context.l10n.titleFieldLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted))),
            Text('$titleLen / 40',
                style: AppText.caption.copyWith(color: context.c.inkFaint)),
          ],
        ),
        const SizedBox(height: AppSpace.space2),
        Container(
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.line),
          ),
          child: TextField(
            controller: _titleCtrl,
            maxLength: 40,
            style: AppText.bodyMd.copyWith(color: context.c.ink),
            decoration: InputDecoration(
              border: InputBorder.none,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space4, vertical: AppSpace.space3),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: AppSpace.space4),

        // Body field with counter
        Row(
          children: [
            Expanded(
                child: Text(context.l10n.bodyFieldLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted))),
            Text('$bodyLen / 60',
                style: AppText.caption.copyWith(color: context.c.inkFaint)),
          ],
        ),
        const SizedBox(height: AppSpace.space2),
        TextField(
          controller: _bodyCtrl,
          maxLength: 60,
          maxLines: 3,
          style: AppText.bodyMd.copyWith(color: context.c.ink),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              borderSide: BorderSide(color: context.c.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              borderSide: BorderSide(color: context.c.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              borderSide: BorderSide(color: context.c.accent, width: 2),
            ),
            filled: true,
            fillColor: context.c.bgRaised,
            counterText: '',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpace.space4),

        // Preview card
        Text(context.l10n.phonePreviewLabel,
            style: AppText.caption.copyWith(color: context.c.inkMuted)),
        const SizedBox(height: AppSpace.space2),
        Container(
          padding: const EdgeInsets.all(AppSpace.space4),
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("DUDE'S",
                  style: AppText.caption.copyWith(color: context.c.inkMuted)),
              const SizedBox(height: AppSpace.space1),
              Text(_titleCtrl.text,
                  style: AppText.bodySm.copyWith(color: context.c.ink)),
              Text(_bodyCtrl.text,
                  style: AppText.caption.copyWith(color: context.c.inkMuted)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.space3),

        // Warning info card
        Container(
          padding: const EdgeInsets.all(AppSpace.space4),
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 20, color: context.c.inkMuted),
              const SizedBox(width: AppSpace.space3),
              Expanded(
                child: Text(
                  context.l10n.campaignNoEngWarning,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(BuildContext context, List<_Filter> audienceFilters) {
    return ListView(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space5, vertical: AppSpace.space4),
      children: [
        Text(context.l10n.campaignStep2Header,
            style: AppText.caption.copyWith(color: context.c.inkMuted)),
        const SizedBox(height: AppSpace.space4),

        // Total audience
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.allClientsLabel,
                        style:
                            AppText.bodySm.copyWith(color: context.c.ink)),
                    Text(context.l10n.campaignAudienceCountDemo,
                        style: AppText.caption
                            .copyWith(color: context.c.inkMuted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  size: 18, color: context.c.inkMuted),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.space3),

        // Filters
        ...audienceFilters.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.space2),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.space4, vertical: AppSpace.space3),
                decoration: BoxDecoration(
                  color: context.c.bgRaised,
                  borderRadius:
                      BorderRadius.circular(AppRadius.radiusMd),
                  border: Border.all(color: context.c.line),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(f.label,
                          style: AppText.caption
                              .copyWith(color: context.c.inkMuted)),
                    ),
                    Text(f.value,
                        style:
                            AppText.caption.copyWith(color: context.c.ink)),
                  ],
                ),
              ),
            )),
        const SizedBox(height: AppSpace.space3),

        // Recipients count
        Container(
          padding: const EdgeInsets.all(AppSpace.space4),
          decoration: BoxDecoration(
            color: context.c.accentWash,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.accent),
          ),
          child: Row(
            children: [
              Icon(Icons.people_outline, size: 20, color: context.c.accent),
              const SizedBox(width: AppSpace.space3),
              Expanded(
                child: Text(
                  context.l10n.campaignRecipientsInfo,
                  style:
                      AppText.bodySm.copyWith(color: context.c.accent),
                ),
              ),
              Text('128',
                  style: AppText.amountMd
                      .copyWith(color: context.c.accent)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.space4),

        // When to send
        Text(context.l10n.whenLabel,
            style: AppText.caption.copyWith(color: context.c.inkMuted)),
        const SizedBox(height: AppSpace.space2),
        Container(
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.line),
          ),
          child: Column(
            children: [
              _RadioRow(
                label: context.l10n.sendNowOption,
                value: false,
                groupValue: _scheduleEnabled,
                onTap: () => setState(() => _scheduleEnabled = false),
              ),
              Container(height: 1, color: context.c.line),
              _RadioRow(
                label: context.l10n.scheduleOption,
                value: true,
                groupValue: _scheduleEnabled,
                onTap: () => setState(() => _scheduleEnabled = true),
              ),
              if (_scheduleEnabled) ...[
                Container(height: 1, color: context.c.line),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.scheduleDateLabel,
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted)),
                            Text(_scheduleDate,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.scheduleTimeLabel,
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted)),
                            Text(_scheduleTime,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.space2),
        Container(
          padding: const EdgeInsets.all(AppSpace.space3),
          decoration: BoxDecoration(
            color: context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            border: Border.all(color: context.c.line),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: context.c.inkMuted),
              const SizedBox(width: AppSpace.space2),
              Expanded(
                child: Text(
                  context.l10n.quietHoursNote,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDock(BuildContext context) {
    return Container(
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
              onPressed: () {
                if (_step == 0) {
                  setState(() => _step = 1);
                } else {
                  context.pop();
                }
              },
              child: Text(
                  _step == 0 ? context.l10n.selectAudienceButton : context.l10n.scheduleCampaignButton),
            ),
          ),
          const SizedBox(height: AppSpace.space2),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.pop(),
              child: Text(context.l10n.saveDraftButton,
                  style: AppText.bodySm
                      .copyWith(color: context.c.inkMuted)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  final String label;
  final bool value;
  final bool groupValue;
  final VoidCallback onTap;

  const _RadioRow({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space4, vertical: AppSpace.space3),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: isSelected ? context.c.accent : context.c.line,
                    width: isSelected ? 6 : 2),
                color: context.c.bgRaised,
              ),
            ),
            const SizedBox(width: AppSpace.space3),
            Text(label, style: AppText.bodyMd.copyWith(color: context.c.ink)),
          ],
        ),
      ),
    );
  }
}

class _Filter {
  final String label;
  final String value;
  const _Filter({required this.label, required this.value});
}
