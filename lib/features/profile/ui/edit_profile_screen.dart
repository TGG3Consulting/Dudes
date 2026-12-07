import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/back_navigation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../auth/domain/auth_provider.dart';
import '../../../core/locale/l10n_extension.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  void _loadProfile() {
    final profile = ref.read(profileProvider).valueOrNull;
    final user = ref.read(currentUserProvider);
    _nameCtrl.text = profile?['full_name'] as String? ??
        user?.userMetadata?['full_name'] as String? ??
        '';
    _phoneCtrl.text = profile?['phone'] as String? ??
        profile?['phone_number'] as String? ??
        '';
    _ageCtrl.text = (profile?['age'] as int?)?.toString() ?? '';
  }

  String _initials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;
      final age = int.tryParse(_ageCtrl.text.trim());
      await Supabase.instance.client.from('profiles').update({
        'full_name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        if (age != null) 'age': age,
      }).eq('id', user.id);
      ref.invalidate(profileProvider);
      if (mounted) context.popOrGo('/profile');
    } catch (_) {
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final email = user?.email ?? '';
    final initials = _initials(_nameCtrl.text.isNotEmpty ? _nameCtrl.text : '?');

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(fallbackLocation: '/profile'),
        titleText: context.l10n.editProfileTitle,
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
                // Avatar centered
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: context.c.accentWash,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.c.accent),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style:
                          AppText.headingMd.copyWith(color: context.c.accent),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space5),

                // Full name field
                _FieldLabel(label: context.l10n.fullNameFieldLabel),
                const SizedBox(height: AppSpace.space2),
                TextField(
                  controller: _nameCtrl,
                  style: AppText.bodyMd.copyWith(color: context.c.ink),
                  decoration: InputDecoration(
                    hintText: context.l10n.fullNameHint,
                    hintStyle:
                        AppText.bodyMd.copyWith(color: context.c.inkMuted),
                    filled: true,
                    fillColor: context.c.bgRaised,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.space4,
                        vertical: AppSpace.space3),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.accent, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Phone field
                _FieldLabel(label: context.l10n.phoneLabel),
                const SizedBox(height: AppSpace.space2),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: AppText.tabular.copyWith(color: context.c.ink),
                  decoration: InputDecoration(
                    hintText: '+374 XX XXX XXX',
                    hintStyle:
                        AppText.tabular.copyWith(color: context.c.inkMuted),
                    filled: true,
                    fillColor: context.c.bgRaised,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.space4,
                        vertical: AppSpace.space3),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.accent, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Age field
                _FieldLabel(label: context.l10n.ageFieldLabel),
                const SizedBox(height: AppSpace.space2),
                TextField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  style: AppText.tabular.copyWith(color: context.c.ink),
                  decoration: InputDecoration(
                    hintText: '—',
                    hintStyle:
                        AppText.tabular.copyWith(color: context.c.inkMuted),
                    filled: true,
                    fillColor: context.c.bgRaised,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.space4,
                        vertical: AppSpace.space3),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.radiusMd),
                      borderSide: BorderSide(color: context.c.accent, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Email field (locked)
                _FieldLabel(label: context.l10n.emailFieldLabel),
                const SizedBox(height: AppSpace.space2),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space4, vertical: AppSpace.space3),
                  decoration: BoxDecoration(
                    color: context.c.bgBase,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(
                        color: context.c.line,
                        style: BorderStyle.solid),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline,
                          size: 18, color: context.c.inkMuted),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Text(
                          email.isNotEmpty ? email : '—',
                          style: AppText.bodyMd
                              .copyWith(color: context.c.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space2),
                Text(
                  context.l10n.emailChangeHint,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
              ],
            ),
          ),
          // Dock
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
                child: Text(context.l10n.saveButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppText.caption.copyWith(color: context.c.inkMuted),
    );
  }
}
