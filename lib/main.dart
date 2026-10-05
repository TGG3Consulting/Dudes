import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/router/app_router.dart';
import 'core/providers/theme_provider.dart';
import 'core/locale/locale_provider.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';
import 'core/services/notification_service.dart';
import 'features/auth/domain/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    initializeDateFormatting('ru'),
    initializeDateFormatting('hy'),
    initializeDateFormatting('en'),
  ]);

  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://ycwdiotwqirjjxzhggac.supabase.co',
    ),
    publishableKey: const String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
      defaultValue: 'sb_publishable_P2icIVYU4Z8_A4pbOUTjSQ_zR0TWhCh',
    ),
  );

  await NotificationService.initialize();

  runApp(const ProviderScope(child: DudesApp()));
}

// Syncs OneSignal user identity with Supabase auth state.
final _onesignalAuthSyncProvider = Provider<void>((ref) {
  ref.listen(authStateProvider, (_, next) {
    next.whenData((state) {
      if (state.event == AuthChangeEvent.signedIn) {
        final userId = state.session?.user.id;
        if (userId != null) {
          NotificationService.setUser(userId);
          NotificationService.requestPermission();
        }
      } else if (state.event == AuthChangeEvent.signedOut) {
        NotificationService.clearUser();
      }
    });
  });
});

class DudesApp extends ConsumerWidget {
  const DudesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Activate auth sync side-effect
    ref.watch(_onesignalAuthSyncProvider);

    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    // Hand router reference to notification service for tap navigation
    NotificationService.setRouter(router);

    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: "Dude's Barber Shop",
      debugShowCheckedModeBanner: false,
      locale: locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ru'),
        Locale('hy'),
      ],
    );
  }
}
