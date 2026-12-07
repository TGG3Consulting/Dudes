import 'package:flutter/material.dart';
import '../../../core/router/back_navigation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../core/locale/l10n_extension.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _saving = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_newCtrl.text != _confirmCtrl.text) return;
    setState(() => _saving = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: _newCtrl.text.trim()),
      );
      if (mounted) context.popOrGo('/profile');
    } catch (_) {
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(fallbackLocation: '/profile'),
        titleText: context.l10n.changePasswordTitle,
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
                _FieldLabel(label: context.l10n.currentPasswordLabel),
                const SizedBox(height: AppSpace.space2),
                _PasswordField(
                  controller: _currentCtrl,
                  visible: _showCurrent,
                  onToggle: () =>
                      setState(() => _showCurrent = !_showCurrent),
                ),
                const SizedBox(height: AppSpace.space4),

                _FieldLabel(label: context.l10n.newPasswordLabel),
                const SizedBox(height: AppSpace.space2),
                _PasswordField(
                  controller: _newCtrl,
                  visible: _showNew,
                  onToggle: () => setState(() => _showNew = !_showNew),
                ),
                const SizedBox(height: AppSpace.space1),
                Text(
                  context.l10n.newPasswordHint,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
                const SizedBox(height: AppSpace.space4),

                _FieldLabel(label: context.l10n.confirmPasswordLabel),
                const SizedBox(height: AppSpace.space2),
                _PasswordField(
                  controller: _confirmCtrl,
                  visible: _showConfirm,
                  onToggle: () =>
                      setState(() => _showConfirm = !_showConfirm),
                ),
                const SizedBox(height: AppSpace.space5),

                // Info card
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
                      Icon(Icons.info_outline,
                          size: 20, color: context.c.inkMuted),
                      const SizedBox(width: AppSpace.space3),
                      Expanded(
                        child: Text(
                          context.l10n.passwordChangeInfoNote,
                          style: AppText.bodySm
                              .copyWith(color: context.c.inkMuted),
                        ),
                      ),
                    ],
                  ),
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

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool visible;
  final VoidCallback onToggle;

  const _PasswordField({
    required this.controller,
    required this.visible,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: !visible,
      style: AppText.tabular.copyWith(color: context.c.ink),
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.lock_outline, size: 20, color: context.c.inkMuted),
        suffixIcon: IconButton(
          icon: Icon(
            visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 20,
            color: context.c.inkMuted,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: context.c.bgRaised,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space4, vertical: AppSpace.space3),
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
