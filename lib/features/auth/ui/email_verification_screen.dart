import 'dart:async';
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

class EmailVerificationScreen extends ConsumerStatefulWidget {
  final String email;
  const EmailVerificationScreen({super.key, required this.email});

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  int _countdown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    setState(() => _countdown = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown <= 0) {
        t.cancel();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  Future<void> _resend() async {
    if (_countdown > 0) return;
    await ref
        .read(authNotifierProvider.notifier)
        .resendVerificationEmail(widget.email);
    if (!mounted || ref.read(authNotifierProvider).hasError) return;
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final bgRaised = context.c.bgRaised;
    final line = context.c.line;

    return Scaffold(
      appBar: const DudesAppBar(
        leading: DudesBackButton(fallbackLocation: '/login'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.space5,
                  AppSpace.space5,
                  AppSpace.space5,
                  AppSpace.space8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Email icon circle
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: context.c.accent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.mail_outline,
                          size: 28,
                          color: context.c.accent,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpace.space4 + AppSpace.space2),

                    Text(
                      context.l10n.emailVerificationHeading,
                      style: AppText.headingMd.copyWith(color: ink),
                    ),

                    const SizedBox(height: AppSpace.space4),

                    RichText(
                      text: TextSpan(
                        style: AppText.bodyMd.copyWith(color: inkMuted),
                        children: [
                          TextSpan(text: context.l10n.emailVerificationBody1),
                          TextSpan(
                            text: widget.email,
                            style: AppText.bodyMd.copyWith(color: ink),
                          ),
                          TextSpan(text: context.l10n.emailVerificationBody2),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpace.space4),

                    // Info card
                    Container(
                      padding: const EdgeInsets.all(AppSpace.space4),
                      decoration: BoxDecoration(
                        color: bgRaised,
                        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(color: line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, size: 20, color: inkMuted),
                          const SizedBox(width: AppSpace.space3),
                          Expanded(
                            child: Text(
                              context.l10n.emailVerificationSpamHint,
                              style: AppText.bodySm.copyWith(color: inkMuted),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpace.space4),

                    // Resend countdown
                    Row(
                      children: [
                        Text(
                          context.l10n.emailVerificationResendCountdown,
                          style: AppText.bodySm.copyWith(color: inkMuted),
                        ),
                        SizedBox(width: AppSpace.space2),
                        Text(
                          _countdown > 0
                              ? '00:${_countdown.toString().padLeft(2, '0')}'
                              : '—',
                          style: AppText.tabular.copyWith(
                            color: context.c.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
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
                      padding: const EdgeInsets.only(bottom: AppSpace.space2),
                      child: Text(
                        context.l10n.requestFailed,
                        style: AppText.caption.copyWith(color: context.c.error),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _countdown > 0 || authState.isLoading
                          ? null
                          : _resend,
                      child: Text(context.l10n.emailVerificationResendButton),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        context.l10n.emailVerificationAlreadyConfirmed,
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
