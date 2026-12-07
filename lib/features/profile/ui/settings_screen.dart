import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/services/legal_documents.dart';
import '../../auth/domain/auth_provider.dart';
import '../../../core/locale/locale_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../core/locale/l10n_extension.dart';
import '../../../core/providers/package_info_provider.dart';

class _NotifNotifier extends StateNotifier<bool> {
  final String _key;
  _NotifNotifier(this._key, bool defaultVal) : super(defaultVal) {
    _load(defaultVal);
  }
  Future<void> _load(bool defaultVal) async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? defaultVal;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

final _notifOrdersProvider = StateNotifierProvider<_NotifNotifier, bool>(
    (ref) => _NotifNotifier('notif_orders', true));
final _notifBonusProvider = StateNotifierProvider<_NotifNotifier, bool>(
    (ref) => _NotifNotifier('notif_bonus', false));

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _saveProfilePreferences(
    BuildContext context,
    WidgetRef ref,
    Map<String, Object> data,
  ) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    try {
      await ref
          .read(supabaseClientProvider)
          .from('profiles')
          .update(data)
          .eq('id', user.id)
          .select('id')
          .single();
      if (context.mounted) ref.invalidate(profileProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.requestFailed)),
        );
      }
    }
  }

  Future<void> _selectLanguage(
      BuildContext context, WidgetRef ref, String code) async {
    await ref.read(localeProvider.notifier).setLocale(code);
    if (context.mounted) {
      await _saveProfilePreferences(context, ref, {'preferred_language': code});
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider).languageCode;
    final version = ref.watch(packageInfoProvider).valueOrNull;
    final themeMode = ref.watch(themeModeProvider);
    final profile = ref.watch(profileProvider).valueOrNull;
    final notifBooking = profile?['notif_booking'] == true;
    final notifPromo = profile?['notif_promo'] == true;
    final notifOrders = ref.watch(_notifOrdersProvider);
    final notifBonus = ref.watch(_notifBonusProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: context.l10n.settingsTitle,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space5,
          vertical: AppSpace.space4,
        ),
        children: [
          // Language section
          Text(
            context.l10n.languageSectionHeader,
            style: AppText.caption.copyWith(color: context.c.inkMuted),
          ),
          const SizedBox(height: AppSpace.space3),
          Container(
            decoration: BoxDecoration(
              color: context.c.bgRaised,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              border: Border.all(color: context.c.line),
            ),
            child: Column(
              children: [
                _RadioRow(
                  label: context.l10n.languageArmenian,
                  selected: lang == 'hy',
                  isLast: false,
                  onTap: () => _selectLanguage(context, ref, 'hy'),
                ),
                _RadioRow(
                  label: context.l10n.languageRussian,
                  selected: lang == 'ru',
                  isLast: false,
                  onTap: () => _selectLanguage(context, ref, 'ru'),
                ),
                _RadioRow(
                  label: context.l10n.languageEnglish,
                  selected: lang == 'en',
                  isLast: true,
                  onTap: () => _selectLanguage(context, ref, 'en'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.space2),
          Text(
            context.l10n.languageNotifHint,
            style: AppText.caption.copyWith(color: context.c.inkMuted),
          ),

          const SizedBox(height: AppSpace.space5),

          // Theme section
          Text(
            context.l10n.themeSectionHeader,
            style: AppText.caption.copyWith(color: context.c.inkMuted),
          ),
          const SizedBox(height: AppSpace.space3),
          Container(
            decoration: BoxDecoration(
              color: context.c.bgRaised,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              border: Border.all(color: context.c.line),
            ),
            padding: const EdgeInsets.all(AppSpace.space1),
            child: Row(
              children: [
                _SegItem(
                  label: context.l10n.themeLightOption,
                  selected: themeMode == ThemeMode.light,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setTheme(ThemeMode.light),
                ),
                _SegItem(
                  label: context.l10n.themeDarkOption,
                  selected: themeMode == ThemeMode.dark,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setTheme(ThemeMode.dark),
                ),
                _SegItem(
                  label: context.l10n.themeSystemOption,
                  selected: themeMode == ThemeMode.system,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setTheme(ThemeMode.system),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpace.space5),

          // Notifications section
          Text(
            context.l10n.notificationsSectionHeader,
            style: AppText.caption.copyWith(color: context.c.inkMuted),
          ),
          const SizedBox(height: AppSpace.space3),
          Container(
            decoration: BoxDecoration(
              color: context.c.bgRaised,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              border: Border.all(color: context.c.line),
            ),
            child: Column(
              children: [
                _ToggleRow(
                  title: context.l10n.notifBookingTitle,
                  subtitle: context.l10n.notifBookingSubtitle,
                  value: notifBooking,
                  onChanged: (v) => _saveProfilePreferences(context, ref, {
                    'notif_booking': v,
                    'preferred_language': lang,
                  }),
                  isLast: false,
                ),
                _ToggleRow(
                  title: context.l10n.notifPromoTitle,
                  subtitle: context.l10n.notifPromoSubtitle,
                  value: notifPromo,
                  onChanged: (v) => _saveProfilePreferences(context, ref, {
                    'notif_promo': v,
                    'preferred_language': lang,
                  }),
                  isLast: false,
                ),
                _ToggleRow(
                  title: context.l10n.notifOrdersTitle,
                  subtitle: context.l10n.notifOrdersSubtitle,
                  value: notifOrders,
                  onChanged: (v) =>
                      ref.read(_notifOrdersProvider.notifier).set(v),
                  isLast: false,
                ),
                _ToggleRow(
                  title: context.l10n.notifBonusTitle,
                  subtitle: context.l10n.notifBonusSubtitle,
                  value: notifBonus,
                  onChanged: (v) =>
                      ref.read(_notifBonusProvider.notifier).set(v),
                  isLast: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpace.space4),

          // Legal links
          Container(
            decoration: BoxDecoration(
              color: context.c.bgRaised,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              border: Border.all(color: context.c.line),
            ),
            child: Column(
              children: [
                _LinkRow(
                  label: context.l10n.privacyPolicyLink,
                  isLast: false,
                  onTap: () =>
                      openLegalDocument(context, LegalDocument.privacy),
                ),
                _LinkRow(
                  label: context.l10n.termsOfUseLink,
                  isLast: true,
                  onTap: () => openLegalDocument(context, LegalDocument.terms),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpace.space5),

          // Logo + version footer
          Center(
            child: Opacity(
              opacity: 0.45,
              child: Image.asset(
                isDark
                    ? 'assets/images/dudes-logo-white.png'
                    : 'assets/images/dudes-logo-black.png',
                height: 20,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.space2),
          if (version != null)
            Center(
              child: Text(
                "Dude's ${version.version} (${version.buildNumber})",
                style: AppText.caption.copyWith(color: context.c.inkFaint),
              ),
            ),
          const SizedBox(height: AppSpace.space6),
        ],
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isLast;
  final VoidCallback onTap;

  const _RadioRow({
    required this.label,
    required this.selected,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4,
          vertical: AppSpace.space3,
        ),
        decoration: BoxDecoration(
          border:
              isLast ? null : Border(bottom: BorderSide(color: context.c.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.bodyMd.copyWith(color: context.c.ink),
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? context.c.accent : context.c.line,
                  width: selected ? 2 : 1.5,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.c.accent,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SegItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpace.space2,
            horizontal: AppSpace.space2,
          ),
          decoration: BoxDecoration(
            color: selected ? context.c.bgBase : context.c.bgRaised,
            borderRadius: BorderRadius.circular(AppRadius.radiusSm),
            border: selected ? Border.all(color: context.c.line) : null,
            boxShadow: selected
                ? [BoxShadow(color: context.c.scrim, blurRadius: 4)]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: AppText.caption.copyWith(
                color: selected ? context.c.ink : context.c.inkMuted,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.space4,
        vertical: AppSpace.space3,
      ),
      decoration: BoxDecoration(
        border:
            isLast ? null : Border(bottom: BorderSide(color: context.c.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.bodyMd.copyWith(color: context.c.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppText.caption.copyWith(color: context.c.inkMuted),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: context.c.onAccent,
            activeTrackColor: context.c.accent,
            inactiveThumbColor: context.c.bgBase,
            inactiveTrackColor: context.c.line,
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final String label;
  final bool isLast;
  final VoidCallback onTap;

  const _LinkRow({
    required this.label,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4,
          vertical: AppSpace.space3,
        ),
        decoration: BoxDecoration(
          border:
              isLast ? null : Border(bottom: BorderSide(color: context.c.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.bodyMd.copyWith(color: context.c.ink),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: context.c.inkMuted),
          ],
        ),
      ),
    );
  }
}
