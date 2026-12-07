import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/back_navigation.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../domain/reminder_models.dart';
import '../domain/reminder_provider.dart';

class ReminderFormScreen extends ConsumerStatefulWidget {
  final String? reminderId;
  const ReminderFormScreen({super.key, this.reminderId});

  @override
  ConsumerState<ReminderFormScreen> createState() =>
      _ReminderFormScreenState();
}

class _ReminderFormScreenState extends ConsumerState<ReminderFormScreen> {
  int _days = 0;
  int _hours = 0;
  int _minutes = 30;
  int _langIdx = 1; // 0=Hay 1=Рус 2=Eng
  bool _isActive = true;

  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  bool _initialized = false;
  bool _isSaving = false;
  bool _isDeleting = false;

  static const _masterToken = '{мастер}';
  static const _tokens = ['{имя}', '{мастер}', '{время}', '{услуга}', '{салон}'];

  static const _langCodes = ['hy', 'ru', 'en'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (widget.reminderId == null) {
        // New reminder — set defaults
        _titleCtrl.text = context.l10n.reminderDefaultTitle;
        _bodyCtrl.text = context.l10n.reminderDefaultBody(_masterToken);
      }
      // If editing, data is loaded from provider in build via AsyncValue
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  // ── Populate form from loaded config ──────────────────────────────────────

  void _populateFrom(ReminderConfig config) {
    final parts = config.offsetParts;
    _days = parts.days;
    _hours = parts.hours;
    _minutes = parts.minutes;
    _isActive = config.isActive;
    _titleCtrl.text = config.title;
    _bodyCtrl.text = config.body;
    // Map language code to tab index
    final codeIdx = _langCodes.indexOf(config.language);
    _langIdx = codeIdx >= 0 ? codeIdx : 1;
  }

  // ── Offset helpers ────────────────────────────────────────────────────────

  int get _totalOffsetMinutes =>
      _days * 24 * 60 + _hours * 60 + _minutes;

  String _buildOffsetLabel(BuildContext context) {
    final parts = <String>[];
    if (_days > 0) parts.add('$_days ${context.l10n.unitDays}');
    if (_hours > 0) parts.add('$_hours ${context.l10n.unitHours}');
    if (_minutes > 0) parts.add('$_minutes ${context.l10n.unitMinutes}');
    return parts.isEmpty ? '0 ${context.l10n.unitMinutes}' : parts.join(' ');
  }

  // ── Save ──────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final config = ReminderConfig(
        id: widget.reminderId,
        offsetMinutes: _totalOffsetMinutes,
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
        language: _langCodes[_langIdx],
        isActive: _isActive,
      );
      await saveReminderConfig(config);
      // Invalidate list so ReminderSettingsScreen refreshes
      ref.invalidate(reminderConfigsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.reminderSavedSnackbar),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.popOrGo('/admin/reminders');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${context.l10n.errorGeneric}: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: context.c.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  Future<void> _delete() async {
    if (_isDeleting || widget.reminderId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteReminderButton),
        content: Text(context.l10n.deleteReminderConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.l10n.deleteReminderButton,
              style: TextStyle(color: context.c.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await deleteReminderConfig(widget.reminderId!);
      ref.invalidate(reminderConfigsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.reminderDeletedSnackbar),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.popOrGo('/admin/reminders');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${context.l10n.errorGeneric}: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: context.c.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // When editing an existing reminder, watch provider and populate once loaded
    if (widget.reminderId != null) {
      final asyncConfig = ref.watch(reminderConfigProvider(widget.reminderId!));
      asyncConfig.whenData((config) {
        if (config != null && _titleCtrl.text.isEmpty) {
          // Use post-frame to avoid setState during build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _populateFrom(config));
          });
        }
      });
    }

    final langs = [context.l10n.langTabHay, context.l10n.langTabRus, context.l10n.langTabEng];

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
        leading: const DudesBackButton(fallbackLocation: '/admin/reminders'),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.reminderFormTitle,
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
                Text(context.l10n.offsetBeforeBookingLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space3),

                // Offset row
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Row(
                    children: [
                      _OffsetCol(
                          label: context.l10n.offsetDaysLabel,
                          value: _days,
                          onDec: () =>
                              setState(() => _days = (_days - 1).clamp(0, 30)),
                          onInc: () => setState(() => _days++)),
                      const SizedBox(width: AppSpace.space2),
                      _OffsetCol(
                          label: context.l10n.offsetHoursLabel,
                          value: _hours,
                          onDec: () => setState(
                              () => _hours = (_hours - 1).clamp(0, 23)),
                          onInc: () => setState(
                              () => _hours = (_hours + 1).clamp(0, 23))),
                      const SizedBox(width: AppSpace.space2),
                      _OffsetCol(
                          label: context.l10n.offsetMinutesLabel,
                          value: _minutes,
                          onDec: () => setState(
                              () => _minutes = (_minutes - 15).clamp(0, 59)),
                          onInc: () => setState(
                              () => _minutes = (_minutes + 15).clamp(0, 59))),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space2),

                // Send preview
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space4, vertical: AppSpace.space3),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Text(
                    '${context.l10n.reminderSendPreview(_buildOffsetLabel(context))}\n${context.l10n.reminderSendExampleLine}',
                    style: AppText.caption.copyWith(color: context.c.inkMuted),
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
                              color: isOn
                                  ? context.c.bgBase
                                  : context.c.bgRaised,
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

                // Title field
                Row(
                  children: [
                    Expanded(
                        child: Text(context.l10n.reminderTitleFieldLabel,
                            style: AppText.caption
                                .copyWith(color: context.c.inkMuted))),
                    Text('${_titleCtrl.text.length} / 40',
                        style: AppText.caption
                            .copyWith(color: context.c.inkFaint)),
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
                          horizontal: AppSpace.space4,
                          vertical: AppSpace.space3),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Body field
                Row(
                  children: [
                    Expanded(
                        child: Text(context.l10n.reminderBodyFieldLabel,
                            style: AppText.caption
                                .copyWith(color: context.c.inkMuted))),
                    Text('${_bodyCtrl.text.length} / 60',
                        style: AppText.caption
                            .copyWith(color: context.c.inkFaint)),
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
                const SizedBox(height: AppSpace.space2),

                // Token chips
                Wrap(
                  spacing: AppSpace.space2,
                  runSpacing: AppSpace.space2,
                  children: _tokens.map((t) => GestureDetector(
                        onTap: () {
                          final sel = _bodyCtrl.selection;
                          final text = _bodyCtrl.text;
                          final safeStart =
                              sel.start.clamp(0, text.length);
                          final safeEnd =
                              sel.end.clamp(0, text.length);
                          final newText =
                              text.replaceRange(safeStart, safeEnd, t);
                          _bodyCtrl.text = newText;
                          _bodyCtrl.selection = TextSelection.collapsed(
                              offset: safeStart + t.length);
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.space2, vertical: 1),
                          decoration: BoxDecoration(
                            color: context.c.bgRaised,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusPill),
                            border: Border.all(color: context.c.line),
                          ),
                          child: Text(t,
                              style: AppText.caption
                                  .copyWith(color: context.c.inkMuted)),
                        ),
                      )).toList(),
                ),
                const SizedBox(height: AppSpace.space4),

                // Preview card
                Text(context.l10n.reminderPreviewLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted)),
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
                      Text(context.l10n.reminderNotificationSenderPreview,
                          style: AppText.caption
                              .copyWith(color: context.c.inkMuted)),
                      const SizedBox(height: AppSpace.space1),
                      Text(_titleCtrl.text,
                          style: AppText.bodySm
                              .copyWith(color: context.c.ink)),
                      Text(
                          _bodyCtrl.text.replaceAll(
                              _masterToken,
                              context.l10n.reminderPreviewBarberSample),
                          style: AppText.caption
                              .copyWith(color: context.c.inkMuted)),
                    ],
                  ),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.reminderActiveLabel,
                                style: AppText.bodySm
                                    .copyWith(color: context.c.ink)),
                            Text(
                                context.l10n.reminderActiveSubLabel,
                                style: AppText.caption
                                    .copyWith(color: context.c.inkMuted)),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        activeThumbColor: context.c.accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom action bar ────────────────────────────────────────────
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
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.l10n.saveReminderButton),
                  ),
                ),
                if (widget.reminderId != null) ...[
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _isDeleting ? null : _delete,
                      icon: _isDeleting
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: context.c.error,
                              ),
                            )
                          : Icon(Icons.delete_outline,
                              size: 16, color: context.c.error),
                      label: Text(context.l10n.deleteReminderButton,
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

// ── Offset column widget ──────────────────────────────────────────────────────

class _OffsetCol extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback onDec;
  final VoidCallback onInc;

  const _OffsetCol({
    required this.label,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label,
              style: AppText.caption.copyWith(color: context.c.inkMuted)),
          const SizedBox(height: AppSpace.space2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onDec,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: context.c.bgBase,
                    borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Icon(Icons.remove, size: 16, color: context.c.ink),
                ),
              ),
              SizedBox(
                width: 36,
                child: Center(
                  child: Text('$value',
                      style: AppText.bodyMd.copyWith(color: context.c.ink)),
                ),
              ),
              GestureDetector(
                onTap: onInc,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: context.c.bgBase,
                    borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Icon(Icons.add, size: 16, color: context.c.ink),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
