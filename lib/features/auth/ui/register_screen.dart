import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/locale/l10n_extension.dart';
import '../../../core/services/legal_documents.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../domain/auth_provider.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreeToTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeToTerms) {
      setState(() => _showTermsError = true);
      return;
    }
    setState(() => _showTermsError = false);
    final email = _emailController.text.trim();
    final result = await ref.read(authNotifierProvider.notifier).signUp(
          email: email,
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
          phone: _phoneController.text,
        );
    if (!mounted || result == null || result.session != null) return;
    context.go('/verify-email', extra: email);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final line = context.c.line;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: context.l10n.registerTitle,
        actions: [
          Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/images/dudes-logo-white.png'
                : 'assets/images/dudes-logo-black.png',
            height: 18,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          const SizedBox(width: AppSpace.space2),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.space5,
                  AppSpace.space4,
                  AppSpace.space5,
                  AppSpace.space8,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full name
                      _FieldLabel(context.l10n.registerFieldFullName),
                      const SizedBox(height: AppSpace.space2),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        style: AppText.bodyMd.copyWith(color: ink),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? context.l10n.registerFullNameError
                            : null,
                      ),

                      const SizedBox(height: AppSpace.space4),

                      // Email
                      _FieldLabel(context.l10n.registerFieldEmail),
                      const SizedBox(height: AppSpace.space2),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: AppText.bodyMd.copyWith(color: ink),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.mail_outline,
                              size: 20, color: inkMuted),
                        ),
                        validator: (v) => v == null || !v.contains('@')
                            ? context.l10n.registerEmailError
                            : null,
                      ),

                      const SizedBox(height: AppSpace.space4),

                      // Phone + Age row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel(context.l10n.registerFieldPhone),
                                const SizedBox(height: AppSpace.space2),
                                TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  style: AppText.tabular.copyWith(color: ink),
                                  decoration: InputDecoration(
                                    prefixText: '+374 ',
                                    prefixStyle: TextStyle(
                                      fontFamily: 'JetBrains Mono',
                                      color: context.c.accent,
                                    ),
                                  ),
                                  validator: (value) =>
                                      registrationPhone(value ?? '') == null
                                          ? context.l10n.registerPhoneError
                                          : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.space3),
                          SizedBox(
                            width: 104,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel(context.l10n.registerFieldAge),
                                const SizedBox(height: AppSpace.space2),
                                TextFormField(
                                  controller: _ageController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  textInputAction: TextInputAction.next,
                                  style: AppText.tabular.copyWith(color: ink),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpace.space4),

                      // Password
                      _FieldLabel(context.l10n.registerFieldPassword),
                      const SizedBox(height: AppSpace.space2),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        style: AppText.bodyMd.copyWith(color: ink),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.lock_outline,
                              size: 20, color: inkMuted),
                          helperText: context.l10n.registerPasswordHelper,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: inkMuted,
                            ),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 8
                            ? context.l10n.registerPasswordError
                            : null,
                      ),

                      const SizedBox(height: AppSpace.space4),

                      // Confirm password
                      _FieldLabel(context.l10n.registerFieldConfirmPassword),
                      const SizedBox(height: AppSpace.space2),
                      TextFormField(
                        controller: _confirmController,
                        obscureText: _obscureConfirm,
                        textInputAction: TextInputAction.done,
                        style: AppText.bodyMd.copyWith(color: ink),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.lock_outline,
                              size: 20, color: inkMuted),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: inkMuted,
                            ),
                            onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        validator: (v) => v != _passwordController.text
                            ? context.l10n.registerPasswordMismatchError
                            : null,
                      ),

                      SizedBox(height: AppSpace.space4),

                      // Terms checkbox
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () =>
                                setState(() => _agreeToTerms = !_agreeToTerms),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: _agreeToTerms
                                    ? context.c.accent
                                    : Colors.transparent,
                                border: Border.all(
                                  color: _agreeToTerms
                                      ? context.c.accent
                                      : context.c.lineStrong,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radiusSm),
                              ),
                              child: _agreeToTerms
                                  ? Icon(
                                      Icons.check,
                                      size: 16,
                                      color: context.c.onAccent,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: AppSpace.space3),
                          Expanded(
                            child: Text(
                              context.l10n.registerTermsConsent,
                              style: AppText.bodySm.copyWith(color: inkMuted),
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: AppSpace.space2,
                        children: [
                          TextButton(
                            onPressed: () =>
                                openLegalDocument(context, LegalDocument.terms),
                            child: Text(context.l10n.termsOfUseLink),
                          ),
                          TextButton(
                            onPressed: () => openLegalDocument(
                                context, LegalDocument.privacy),
                            child: Text(context.l10n.privacyPolicyLink),
                          ),
                        ],
                      ),
                      if (_showTermsError)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.space2),
                          child: Text(
                            context.l10n.registerTermsError,
                            style: AppText.caption
                                .copyWith(color: context.c.error),
                          ),
                        ),
                    ],
                  ),
                ),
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
                color: bgBase,
                border: Border(top: BorderSide(color: line)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (authState.hasError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.space3),
                      child: Text(
                        context.l10n.authError,
                        style: AppText.caption.copyWith(color: context.c.error),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authState.isLoading ? null : _register,
                      child: authState.isLoading
                          ? const SizedBox(width: 20, height: 20)
                          : Text(context.l10n.registerButton),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final inkMuted = Theme.of(context).brightness == Brightness.dark
        ? context.c.inkMuted
        : context.c.inkMuted;
    return Text(
      text.toUpperCase(),
      style: AppText.caption.copyWith(color: inkMuted),
    );
  }
}
