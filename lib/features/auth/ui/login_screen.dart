import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/locale/l10n_extension.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../domain/auth_provider.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authNotifierProvider.notifier).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final accentInk = context.c.accentInk;
    final bgBase = context.c.bgBase;
    final line = context.c.line;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: const DudesAppBar(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.space5),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo — theme-dependent mark, 52px, aligned start
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Image.asset(
                          Theme.of(context).brightness == Brightness.dark
                              ? 'assets/images/dudes-logo-white.png'
                              : 'assets/images/dudes-logo-black.png',
                          height: 52,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Text(
                            "DUDE'S",
                            style: AppText.headingMd.copyWith(color: context.c.ink),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpace.space5 + AppSpace.space2),

                      // Heading
                      Text(
                        context.l10n.loginHeading,
                        style: AppText.headingLg.copyWith(color: ink),
                      ),

                      const SizedBox(height: AppSpace.space5),

                      // Email field
                      _FieldLabel(context.l10n.loginFieldEmail),
                      const SizedBox(height: AppSpace.space2),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: AppText.bodyMd.copyWith(color: ink),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.mail_outline, size: 20, color: inkMuted),
                          hintText: context.l10n.loginEmailHint,
                        ),
                        validator: (v) =>
                            v == null || !v.contains('@') ? context.l10n.loginEmailError : null,
                      ),

                      const SizedBox(height: AppSpace.space5),

                      // Password field
                      _FieldLabel(context.l10n.loginFieldPassword),
                      const SizedBox(height: AppSpace.space2),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _login(),
                        style: AppText.bodyMd.copyWith(color: ink),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.lock_outline, size: 20, color: inkMuted),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: inkMuted,
                            ),
                            onPressed: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? context.l10n.loginPasswordError : null,
                      ),

                      const SizedBox(height: AppSpace.space5),

                      // Forgot password link
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () => context.push('/forgot-password'),
                          child: Text(
                            context.l10n.loginForgotPassword,
                            style: AppText.bodySm.copyWith(
                              color: accentInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpace.space8),
                    ],
                  ),
                ),
              ),
            ),

            // Dock (fixed bottom)
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpace.space5,
                AppSpace.space3,
                AppSpace.space5,
                AppSpace.space5 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: bgBase,
                border: Border(
                  top: BorderSide(color: line),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (authState.hasError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.space3),
                      child: Text(
                        authState.error.toString(),
                        style: AppText.caption.copyWith(color: context.c.error),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authState.isLoading ? null : _login,
                      child: authState.isLoading
                          ? const SizedBox(width: 20, height: 20)
                          : Text(context.l10n.loginButton),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Text(
                        context.l10n.loginNoAccount,
                        style: AppText.bodySm.copyWith(color: inkMuted),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/register'),
                        child: Text(
                          context.l10n.loginRegisterLink,
                          style: AppText.bodySm.copyWith(
                            color: accentInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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
