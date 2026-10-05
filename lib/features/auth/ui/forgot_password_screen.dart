import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../domain/auth_provider.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authNotifierProvider.notifier)
        .resetPassword(_emailController.text.trim());
    if (mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return _sent ? _SuccessView(email: _emailController.text.trim()) : _FormView(
      formKey: _formKey,
      emailController: _emailController,
      onSend: _send,
      authState: ref.watch(authNotifierProvider),
    );
  }
}

class _FormView extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final VoidCallback onSend;
  final AsyncValue<dynamic> authState;

  const _FormView({
    required this.formKey,
    required this.emailController,
    required this.onSend,
    required this.authState,
  });

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final line = context.c.line;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: const DudesAppBar(
        leading: DudesBackButton(),
        titleText: 'ПАРОЛЬ',
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.space5,
                  AppSpace.space5,
                  AppSpace.space5,
                  AppSpace.space8,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ВОССТАНОВИМ\nДОСТУП',
                        style: AppText.headingMd.copyWith(color: ink),
                      ),

                      const SizedBox(height: AppSpace.space4),

                      Text(
                        'Укажите почту, на которую регистрировались. Пришлём ссылку для нового пароля.',
                        style: AppText.bodyMd.copyWith(color: inkMuted),
                      ),

                      const SizedBox(height: AppSpace.space5),

                      _FieldLabel('Email'),
                      const SizedBox(height: AppSpace.space2),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        style: AppText.bodyMd.copyWith(color: ink),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.mail_outline,
                              size: 20, color: inkMuted),
                          hintText: 'name@mail.com',
                        ),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Введите корректный email'
                            : null,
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
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: authState.isLoading ? null : onSend,
                  child: authState.isLoading
                      ? const SizedBox(width: 20, height: 20)
                      : const Text('ОТПРАВИТЬ ССЫЛКУ'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final String email;
  const _SuccessView({required this.email});

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final line = context.c.line;

    return Scaffold(
      appBar: DudesAppBar(
        leading: Image.asset(
          Theme.of(context).brightness == Brightness.dark
              ? 'assets/images/dudes-logo-white.png'
              : 'assets/images/dudes-logo-black.png',
          height: 20,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.close, size: 20, color: context.c.ink),
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpace.space5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Success icon circle
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: context.c.accent.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.check,
                            size: 28,
                            color: context.c.accent,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpace.space5),

                      Text(
                        'ПИСЬМО\nОТПРАВЛЕНО',
                        textAlign: TextAlign.center,
                        style: AppText.headingMd.copyWith(color: ink),
                      ),

                      const SizedBox(height: AppSpace.space4),

                      Text(
                        'Ссылка действует час. Если не пришло — проверьте адрес и попробуйте снова.',
                        textAlign: TextAlign.center,
                        style: AppText.bodyMd.copyWith(color: inkMuted),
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
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('ВЕРНУТЬСЯ КО ВХОДУ'),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => context.go('/forgot-password'),
                      child: Text(
                        'Отправить ещё раз',
                        style: AppText.bodySm.copyWith(color: inkMuted),
                      ),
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
