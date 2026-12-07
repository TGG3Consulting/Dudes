import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/back_navigation.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../domain/campaign_model.dart';
import '../domain/campaigns_provider.dart';

class CreateCampaignScreen extends ConsumerStatefulWidget {
  /// null = creating a new campaign; non-null = editing / viewing existing
  final String? campaignId;
  final List<String>? audienceIds;

  const CreateCampaignScreen({super.key, this.campaignId, this.audienceIds});

  @override
  ConsumerState<CreateCampaignScreen> createState() =>
      _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends ConsumerState<CreateCampaignScreen> {
  // ── Form controllers ────────────────────────────────────────────────────────
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _minVisitsCtrl = TextEditingController(text: '0');
  final _maxVisitsCtrl = TextEditingController();
  final _minBonusCtrl = TextEditingController(text: '0');

  // ── Local state ─────────────────────────────────────────────────────────────
  String _filterLanguage = 'all';
  Campaign? _loaded; // non-null when editing
  bool _initialised = false;

  // ── Async state ──────────────────────────────────────────────────────────────
  bool _saving = false;
  bool _sending = false;

  // ── Recipients preview (debounced) ──────────────────────────────────────────
  int? _recipientCount;
  bool _countLoading = false;
  Timer? _debounce;
  int _countRequest = 0;

  @override
  void initState() {
    super.initState();
    _minVisitsCtrl.addListener(_scheduleCountRefresh);
    _maxVisitsCtrl.addListener(_scheduleCountRefresh);
    _minBonusCtrl.addListener(_scheduleCountRefresh);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _minVisitsCtrl.dispose();
    _maxVisitsCtrl.dispose();
    _minBonusCtrl.dispose();
    super.dispose();
  }

  void _scheduleCountRefresh() {
    _debounce?.cancel();
    _countRequest++;
    _recipientCount = null;
    _debounce = Timer(const Duration(milliseconds: 600), _refreshCount);
  }

  Future<void> _refreshCount() async {
    if (!mounted) return;
    final request = ++_countRequest;
    setState(() => _countLoading = true);
    try {
      final count = await getRecipientCount(
        filterLanguage: _filterLanguage,
        filterMinVisits: int.tryParse(_minVisitsCtrl.text) ?? 0,
        filterMaxVisits: int.tryParse(_maxVisitsCtrl.text),
        filterMinBonus: int.tryParse(_minBonusCtrl.text) ?? 0,
        filterUserIds: _loaded?.filterUserIds ?? widget.audienceIds,
      );
      if (mounted && request == _countRequest) {
        setState(() {
          _recipientCount = count;
          _countLoading = false;
        });
      }
    } catch (_) {
      if (mounted && request == _countRequest) {
        setState(() {
          _recipientCount = null;
          _countLoading = false;
        });
      }
    }
  }

  void _setLanguage(String lang) {
    setState(() => _filterLanguage = lang);
    _scheduleCountRefresh();
  }

  bool get _isReadOnly => _loaded != null && !_loaded!.isDraft;
  bool get _isNew => widget.campaignId == null && _loaded?.id == null;

  Campaign _buildCampaign({required String status}) => Campaign(
        id: _loaded?.id,
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
        filterLanguage: _filterLanguage,
        filterMinVisits: int.tryParse(_minVisitsCtrl.text) ?? 0,
        filterMaxVisits: int.tryParse(_maxVisitsCtrl.text),
        filterMinBonus: int.tryParse(_minBonusCtrl.text) ?? 0,
        filterUserIds: _loaded?.filterUserIds ?? widget.audienceIds,
        status: status,
      );

  // ── Save as draft ─────────────────────────────────────────────────────────
  Future<void> _saveDraft() async {
    if (_saving || _sending || _isReadOnly) return;
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.fieldRequired)));
      return;
    }
    final max = int.tryParse(_maxVisitsCtrl.text);
    if (max != null && max < (int.tryParse(_minVisitsCtrl.text) ?? 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.invalidAmountError)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await saveCampaign(_buildCampaign(status: 'draft'));
      ref.invalidate(campaignsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.campaignDraftSavedSnack)),
        );
        if (_isNew) {
          context.popOrGo('/admin/campaigns');
        } else {
          setState(() {
            _loaded = saved;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.requestFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ── Send now ───────────────────────────────────────────────────────────────
  Future<void> _confirmAndSend() async {
    if (_saving || _sending || _loaded?.isSent == true) return;
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.fieldRequired)));
      return;
    }

    await _refreshCount();
    if (!mounted) return;
    final count = _recipientCount;
    if (count == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.requestFailed)));
      return;
    }
    if (count == 0 && (_loaded == null || _loaded!.isDraft)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.campaignNoRecipients)),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.c.bgBase,
        title: Text(
          context.l10n.campaignConfirmSendTitle,
          style: AppText.headingSm.copyWith(color: context.c.ink),
        ),
        content: Text(
          context.l10n.campaignConfirmSendBody(count),
          style: AppText.bodyMd.copyWith(color: context.c.inkMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              context.l10n.campaignCancelButton,
              style: AppText.bodySm.copyWith(color: context.c.inkMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.campaignConfirmButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || _sending) return;

    setState(() => _sending = true);
    try {
      // First, save (insert or update) so we have a valid id
      final saved = _loaded?.isDraft == false
          ? _loaded!
          : await saveCampaign(_buildCampaign(status: 'draft'));
      ref.invalidate(campaignsProvider);

      if (mounted) setState(() => _loaded = saved);
      // Keep this draft ID for a retry after a network interruption.
      await sendCampaign(saved.id!);
      ref.invalidate(campaignsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.campaignSentSnack)),
        );
        context.popOrGo('/admin/campaigns');
      }
    } catch (_) {
      final id = _loaded?.id;
      if (mounted && id != null) {
        ref.invalidate(campaignsProvider);
        try {
          final refreshed = await ref.refresh(campaignProvider(id).future);
          if (mounted && refreshed != null) setState(() => _loaded = refreshed);
        } catch (_) {
          // Retry still uses the saved ID.
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.requestFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // ── Delete draft ──────────────────────────────────────────────────────────
  Future<void> _deleteDraft() async {
    if (_loaded?.id == null) return;
    setState(() => _saving = true);
    try {
      await deleteCampaign(_loaded!.id!);
      ref.invalidate(campaignsProvider);
      if (mounted) context.popOrGo('/admin/campaigns');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.requestFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Load existing campaign when editing
    if (widget.campaignId != null && !_initialised) {
      final asyncCampaign = ref.watch(campaignProvider(widget.campaignId!));
      asyncCampaign.whenData((c) {
        if (c != null && !_initialised) {
          _initialised = true;
          _loaded = c;
          _titleCtrl.text = c.title;
          _bodyCtrl.text = c.body;
          _filterLanguage = c.filterLanguage;
          _minVisitsCtrl.text = c.filterMinVisits.toString();
          _maxVisitsCtrl.text = c.filterMaxVisits?.toString() ?? '';
          _minBonusCtrl.text = c.filterMinBonus.toString();
          WidgetsBinding.instance.addPostFrameCallback((_) => _refreshCount());
        }
      });
      if (asyncCampaign.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (_loaded == null) {
        return Scaffold(
          appBar: const DudesAppBar(leading: DudesBackButton()),
          body: Center(
            child: TextButton(
              onPressed: () =>
                  ref.invalidate(campaignProvider(widget.campaignId!)),
              child: Text(context.l10n.retry),
            ),
          ),
        );
      }
    } else if (_isNew && !_initialised) {
      _initialised = true;
      // Trigger initial count
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshCount());
    }

    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.space2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text(
        context.l10n.adminBadgeLabel,
        style: AppText.caption.copyWith(color: context.c.accent),
      ),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(fallbackLocation: '/admin/campaigns'),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.createCampaignTitle,
              style: AppText.headingSm.copyWith(color: context.c.ink),
            ),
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
                horizontal: AppSpace.space5,
                vertical: AppSpace.space4,
              ),
              children: [
                // ── Sent info banner ─────────────────────────────────────────
                if (_isReadOnly && _loaded != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpace.space4),
                    decoration: BoxDecoration(
                      color: context.c.successWash,
                      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      border: Border.all(color: context.c.success),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 20,
                          color: context.c.success,
                        ),
                        const SizedBox(width: AppSpace.space3),
                        Expanded(
                          child: Text(
                            _loaded!.isSent
                                ? context.l10n.campaignSentAtInfo(
                                    _loaded!.sentAtLabel,
                                  )
                                : context.l10n.campaignStatusSending,
                            style: AppText.bodySm.copyWith(
                              color: context.c.success,
                            ),
                          ),
                        ),
                        if (_loaded!.recipientCount != null)
                          Text(
                            context.l10n.campaignRecipientsPreview(
                              _loaded!.recipientCount!,
                            ),
                            style: AppText.caption.copyWith(
                              color: context.c.success,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.space4),
                ],

                // ── Title field ──────────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.titleFieldLabel,
                        style: AppText.caption.copyWith(
                          color: context.c.inkMuted,
                        ),
                      ),
                    ),
                    Text(
                      '${_titleCtrl.text.length} / 40',
                      style: AppText.caption.copyWith(
                        color: context.c.inkFaint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.space2),
                _textField(
                  controller: _titleCtrl,
                  maxLength: 40,
                  readOnly: _isReadOnly,
                ),
                const SizedBox(height: AppSpace.space4),

                // ── Body field ───────────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.bodyFieldLabel,
                        style: AppText.caption.copyWith(
                          color: context.c.inkMuted,
                        ),
                      ),
                    ),
                    Text(
                      '${_bodyCtrl.text.length} / 60',
                      style: AppText.caption.copyWith(
                        color: context.c.inkFaint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.space2),
                _textField(
                  controller: _bodyCtrl,
                  maxLength: 60,
                  maxLines: 3,
                  readOnly: _isReadOnly,
                ),
                const SizedBox(height: AppSpace.space3),

                // ── Push preview ─────────────────────────────────────────────
                Text(
                  context.l10n.phonePreviewLabel,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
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
                      Text(
                        "DUDE'S",
                        style: AppText.caption.copyWith(
                          color: context.c.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpace.space1),
                      Text(
                        _titleCtrl.text,
                        style: AppText.bodySm.copyWith(color: context.c.ink),
                      ),
                      Text(
                        _bodyCtrl.text,
                        style: AppText.caption.copyWith(
                          color: context.c.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space5),

                // ── Audience section ─────────────────────────────────────────
                Text(
                  context.l10n.campaignAudienceLabel,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space3),

                // Language filter
                Text(
                  context.l10n.filterLabelLanguage,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space2),
                _LanguageSegment(
                  selected: _filterLanguage,
                  readOnly: _isReadOnly,
                  onChanged: _setLanguage,
                ),
                const SizedBox(height: AppSpace.space4),

                // Min visits
                Text(
                  context.l10n.campaignMinVisitsLabel,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space2),
                _numberField(controller: _minVisitsCtrl, readOnly: _isReadOnly),
                const SizedBox(height: AppSpace.space2),
                Text(context.l10n.campaignMaxVisitsLabel),
                _numberField(controller: _maxVisitsCtrl, readOnly: _isReadOnly),
                const SizedBox(height: AppSpace.space4),

                // Min bonus
                Text(
                  context.l10n.campaignMinBonusLabel,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space2),
                _numberField(controller: _minBonusCtrl, readOnly: _isReadOnly),
                const SizedBox(height: AppSpace.space4),

                // Recipients preview
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.accentWash,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.accent),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 20,
                        color: context.c.accent,
                      ),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Text(
                          context.l10n.campaignAudienceLabel,
                          style: AppText.bodySm.copyWith(
                            color: context.c.accent,
                          ),
                        ),
                      ),
                      if (_countLoading)
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: context.c.accent,
                          ),
                        )
                      else
                        Text(
                          _recipientCount != null
                              ? context.l10n.campaignRecipientsPreview(
                                  _recipientCount!,
                                )
                              : '—',
                          style: AppText.amountMd.copyWith(
                            color: context.c.accent,
                          ),
                        ),
                    ],
                  ),
                ),

                // Delete button for draft/failed
                if (!_isNew && !_isReadOnly && _loaded != null) ...[
                  const SizedBox(height: AppSpace.space5),
                  TextButton(
                    onPressed: _saving ? null : _deleteDraft,
                    child: Text(
                      context.l10n.campaignDeleteButton,
                      style: AppText.bodySm.copyWith(color: context.c.error),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.space3),
              ],
            ),
          ),

          // ── Bottom dock ──────────────────────────────────────────────────────
          if (_loaded?.isFailed == true || _loaded?.isSending == true)
            TextButton(
              onPressed: _sending ? null : _confirmAndSend,
              child: Text(context.l10n.retry),
            ),
          if (!_isReadOnly)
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
                      onPressed: (_sending || _saving) ? null : _confirmAndSend,
                      child: _sending
                          ? SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                color: context.c.onAccent,
                              ),
                            )
                          : Text(context.l10n.campaignSendNowButton),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: (_saving || _sending) ? null : _saveDraft,
                      child: _saving
                          ? const SizedBox(
                              height: 14,
                              width: 14,
                              child: CircularProgressIndicator(),
                            )
                          : Text(
                              context.l10n.saveDraftButton,
                              style: AppText.bodySm.copyWith(
                                color: context.c.inkMuted,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _textField({
    required TextEditingController controller,
    required int maxLength,
    int maxLines = 1,
    bool readOnly = false,
  }) =>
      TextField(
        controller: controller,
        maxLength: maxLength,
        maxLines: maxLines,
        readOnly: readOnly,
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
          fillColor: readOnly ? context.c.bgBase : context.c.bgRaised,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space4,
            vertical: AppSpace.space3,
          ),
        ),
        onChanged: (_) => setState(() {}),
      );

  Widget _numberField({
    required TextEditingController controller,
    bool readOnly = false,
  }) =>
      TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
          fillColor: readOnly ? context.c.bgBase : context.c.bgRaised,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space4,
            vertical: AppSpace.space3,
          ),
        ),
      );
}

// ── Language segmented control ─────────────────────────────────────────────

class _LanguageSegment extends StatelessWidget {
  final String selected;
  final bool readOnly;
  final ValueChanged<String> onChanged;

  const _LanguageSegment({
    required this.selected,
    required this.readOnly,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      ('all', context.l10n.campaignFilterLangAll),
      ('hy', 'ՀԱՅ'),
      ('ru', 'РУС'),
      ('en', 'ENG'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(color: context.c.line),
      ),
      padding: const EdgeInsets.all(AppSpace.space1),
      child: Row(
        children: options.map((opt) {
          final (code, label) = opt;
          final isOn = selected == code;
          return Expanded(
            child: GestureDetector(
              onTap: readOnly ? null : () => onChanged(code),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: AppSpace.space2),
                decoration: BoxDecoration(
                  color: isOn ? context.c.bgBase : context.c.bgRaised,
                  borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                  border: isOn ? Border.all(color: context.c.line) : null,
                ),
                child: Center(
                  child: Text(
                    label,
                    style: AppText.caption.copyWith(
                      color: isOn ? context.c.ink : context.c.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
