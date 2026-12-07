import 'dart:convert';

import 'package:dudes_barber/features/auth/domain/auth_provider.dart';
import 'package:dudes_barber/features/auth/ui/forgot_password_screen.dart';
import 'package:dudes_barber/features/bonuses/domain/bonus_models.dart';
import 'package:dudes_barber/features/bonuses/domain/bonus_provider.dart';
import 'package:dudes_barber/features/booking/domain/booking_models.dart';
import 'package:dudes_barber/features/booking/domain/booking_provider.dart';
import 'package:dudes_barber/features/booking/domain/salon_time.dart';
import 'package:dudes_barber/features/booking/ui/booking_flow_screen.dart';
import 'package:dudes_barber/features/booking/ui/my_bookings_screen.dart';
import 'package:dudes_barber/features/locations/domain/location_provider.dart';
import 'package:dudes_barber/features/locations/ui/location_picker_screen.dart';
import 'package:dudes_barber/features/profile/ui/profile_screen.dart';
import 'package:dudes_barber/features/shop/cart/ui/cart_screen.dart';
import 'package:dudes_barber/features/shop/domain/shop_models.dart';
import 'package:dudes_barber/features/shop/domain/shop_provider.dart';
import 'package:dudes_barber/l10n/app_localizations.dart';
import 'package:dudes_barber/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _unlinkedBranch = LocationModel(
  id: 'qa',
  name: 'Dudes QA',
  address: 'Test address',
  city: 'Yerevan',
);
const _linkedBranch = LocationModel(
  id: 'komitas',
  name: 'Komitas',
  address: 'Komitas 2',
  city: 'Yerevan',
  altegioBranchId: 101,
);
const _pushkinBranch = LocationModel(
  id: 'pushkin',
  name: 'Pushkin',
  address: '31 Pushkin Street',
  city: 'Yerevan',
  altegioBranchId: 102,
);
const _services = [
  ServiceCategoryModel(
    id: 1,
    name: 'Hair',
    services: [
      ServiceModel(
          altegioId: 24, name: 'QA Haircut', durationMinutes: 30, price: 5000),
    ],
  ),
];
const _unavailable = 'Online booking is currently unavailable at this branch';

class _TestAuth extends AuthNotifier {
  int sends = 0;

  @override
  Future<void> resetPassword(String email) async {
    sends++;
    state = const AsyncData<void>(null);
  }
}

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  List<Override> overrides = const [],
}) async {
  final shellNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
          path: '/login',
          builder: (_, __) => const Scaffold(body: Text('Login page'))),
      GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen()),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (_, __, child) => NavigatorPopHandler<Object?>(
          onPopWithResult: (result) =>
              shellNavigatorKey.currentState?.maybePop(result),
          child: child,
        ),
        routes: [
          GoRoute(
              path: '/home',
              builder: (context, _) => Scaffold(
                    body: TextButton(
                        onPressed: () => context.go('/booking'),
                        child: const Text('Open booking tab')),
                  )),
          GoRoute(
              path: '/booking', builder: (_, __) => const BookingFlowScreen()),
          GoRoute(
              path: '/my-bookings',
              builder: (context, _) => Scaffold(
                    body: TextButton(
                        onPressed: () => context.push('/booking'),
                        child: const Text('Book from my visits')),
                  )),
          GoRoute(
              path: '/profile',
              builder: (context, _) => Scaffold(
                    body: TextButton(
                        onPressed: () => context.push('/locations'),
                        child: const Text('Choose salon from profile')),
                  )),
          GoRoute(
              path: '/locations',
              builder: (_, __) => const LocationPickerScreen()),
          GoRoute(path: '/account', builder: (_, __) => const ProfileScreen()),
          GoRoute(
              path: '/shop',
              builder: (context, _) => Scaffold(
                    body: TextButton(
                        onPressed: () => context.push('/cart'),
                        child: const Text('Open cart')),
                  )),
          GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
        ],
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [
      currentUserProvider.overrideWithValue(null),
      selectedLocationProvider.overrideWith((ref) => null),
      bonusPercentProvider.overrideWith((ref) => 0),
      ...overrides,
    ],
  );
  addTearDown(router.dispose);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(extensions: const [AppColors.light]),
    ),
  ));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'Cancellation uses the owned booking branch even when Altegio metadata differs',
      () {
    final local = AltegioRecord.fromLocalDb({
      'id': 'owned-record',
      'location_id': 'komitas',
      'altegio_record_id': 7,
      'datetime': '2026-12-13T12:00:00+04:00',
      'locations': {'altegio_branch_id': 1414852, 'address': 'Komitas 2'},
    });
    final merged = AltegioRecord.fromJson({
      'id': 7,
      'company_id': 40432,
      'date': '2026-12-13T12:00:00+04:00',
    }, local: local);
    expect(merged.canCancel, isTrue);
    expect(merged.companyId, '1414852');
    expect(merged.address, 'Komitas 2');
    expect(merged.localId, 'owned-record');
    expect(AltegioRecord.fromJson({'id': 7, 'company_id': 40432}).canCancel,
        isFalse);
  });

  test('Booking timestamps without offsets use Yerevan time', () {
    final vendorTime = parseSalonDateTime('2026-12-13T11:00:00');
    expect(vendorTime, DateTime.utc(2026, 12, 13, 7));
    expect(salonWallTime(vendorTime!).hour, 11);
    expect(
      salonWallTime(DateTime.utc(2026, 12, 12, 22)).day,
      13,
    );
  });

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    final manifest = <String, Object>{
      for (final family in [
        'Oswald',
        'Manrope',
        'JetBrainsMono',
        'NotoSansArmenian'
      ])
        for (final weight in [
          'Regular',
          'Medium',
          'SemiBold',
          'Bold',
          'ExtraBold'
        ])
          '$family-$weight.ttf': [
            {'asset': '$family-$weight.ttf'}
          ],
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
      final asset = utf8.decode(message!.buffer.asUint8List(
        message.offsetInBytes,
        message.lengthInBytes,
      ));
      if (asset == 'AssetManifest.bin') {
        return const StandardMessageCodec().encodeMessage(manifest);
      }
      // The engine falls back to its test font. App typography is not under test.
      return manifest.containsKey(asset) ? ByteData(0) : null;
    });
  });

  testWidgets('Close returns to Home from the booking tab without history',
      (tester) async {
    final router = await _open(tester, '/home', overrides: [
      locationsProvider.overrideWith((ref) async => [_unlinkedBranch]),
      altegioServicesProvider.overrideWith((ref, id) async {
        fail('An unlinked branch must not request services');
      }),
    ]);
    await tester.tap(find.text('Open booking tab'));
    await tester.pumpAndSettle();
    expect(find.text(_unavailable), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/home');
  });

  testWidgets('Close returns to the screen that pushed the booking flow',
      (tester) async {
    await _open(tester, '/my-bookings', overrides: [
      locationsProvider.overrideWith((ref) async => [_unlinkedBranch]),
    ]);
    await tester.tap(find.text('Book from my visits'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Book from my visits'), findsOneWidget);
    expect(find.byType(BookingFlowScreen), findsNothing);
  });

  testWidgets('A missing Altegio integration has no futile Retry button',
      (tester) async {
    await _open(tester, '/booking', overrides: [
      locationsProvider.overrideWith((ref) async => [_linkedBranch]),
      altegioServicesProvider.overrideWith((ref, id) async {
        expect(id, '101');
        throw const FunctionException(
            status: 503, details: {'error': 'altegio_unavailable'});
      }),
    ]);
    await tester.tap(find.text('Komitas'));
    await tester.pumpAndSettle();
    expect(find.text(_unavailable), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets(
      'Retry reloads services and system Back returns to the previous booking step',
      (tester) async {
    var calls = 0;
    await _open(tester, '/booking', overrides: [
      locationsProvider.overrideWith((ref) async => [_linkedBranch]),
      altegioServicesProvider.overrideWith((ref, id) async {
        if (++calls == 1) {
          throw const FunctionException(
              status: 502, details: {'error': 'upstream_error'});
        }
        return _services;
      }),
      altegioStaffProvider.overrideWith((ref, params) async => []),
    ]);
    await tester.tap(find.text('Komitas'));
    await tester.pumpAndSettle();
    expect(find.text('Failed to load services'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('Step 1 of 3 · Komitas'), findsOneWidget);
    await tester.tap(find.text('QA Haircut'));
    await tester.pumpAndSettle();
    expect(find.text('BARBER'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('SERVICE'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Open booking tab'), findsOneWidget);
  });

  testWidgets(
      'Leaving booking preserves the exact step and a new booking clears it',
      (tester) async {
    final queriedCompanies = <String>[];
    final router = await _open(tester, '/home', overrides: [
      locationsProvider
          .overrideWith((ref) async => [_linkedBranch, _pushkinBranch]),
      altegioServicesProvider.overrideWith((ref, id) async {
        queriedCompanies.add(id);
        return _services;
      }),
      altegioStaffProvider.overrideWith((ref, params) async => []),
      altegioSlotsProvider.overrideWith((ref, params) async => []),
    ]);
    final homeBooking = find.text('Open booking tab');
    final scope = ProviderScope.containerOf(tester.element(homeBooking));
    scope.read(selectedLocationProvider.notifier).state = _pushkinBranch;
    await tester.tap(homeBooking);
    await tester.pumpAndSettle();
    expect(queriedCompanies, isEmpty);
    await tester.tap(find.text('Komitas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('QA Haircut'));
    await tester.pumpAndSettle();
    expect(find.text('BARBER'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(homeBooking);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Continue booking'));
    await tester.pumpAndSettle();
    expect(find.text('BARBER'), findsOneWidget);
    expect(scope.read(bookingDraftProvider).selectedService?.altegioId, 24);
    router.go('/profile');
    await tester.pumpAndSettle();
    router.go('/booking');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start a new booking'));
    await tester.pumpAndSettle();
    expect(find.text('Komitas'), findsOneWidget);
    expect(find.text('Pushkin'), findsOneWidget);
    expect(scope.read(bookingDraftProvider).selectedService, isNull);
    await tester.tap(find.text('Pushkin'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3 · Pushkin'), findsOneWidget);
    expect(queriedCompanies, ['101', '102']);
  });

  testWidgets(
      'Cancel and confirm close only the cart dialog inside a ShellRoute',
      (tester) async {
    await _open(tester, '/shop');
    final scope =
        ProviderScope.containerOf(tester.element(find.text('Open cart')));
    scope.read(cartProvider.notifier).add(const Product(
          id: 'qa-wax',
          name: 'QA Wax',
          price: 1000,
          stock: 2,
        ));
    await tester.tap(find.text('Open cart'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    final clear = find.text('Clear');
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    await tester
        .tap(find.descendant(of: dialog, matching: find.text('Cancel')));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(find.text('QA Wax'), findsOneWidget);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: dialog, matching: clear));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(find.text('Cart is empty'), findsOneWidget);
  });

  testWidgets('Send again restores the password form twice on the same route',
      (tester) async {
    final auth = _TestAuth();
    await _open(tester, '/forgot-password', overrides: [
      authNotifierProvider.overrideWith(() => auth),
    ]);
    for (var index = 0; index < 2; index++) {
      final email = find.byType(TextFormField);
      await tester.enterText(email, 'qa@example.com');
      await tester.ensureVisible(find.text('SEND LINK'));
      await tester.tap(find.text('SEND LINK'));
      await tester.pumpAndSettle();
      final sendAgain = find.text('Send again');
      await tester.ensureVisible(sendAgain);
      await tester.tap(sendAgain);
      await tester.pumpAndSettle();
      expect(email, findsOneWidget);
    }
    expect(auth.sends, 2);
  });

  testWidgets(
      'Profile displays the selected active salon from the current directory',
      (tester) async {
    tester.view.physicalSize = const Size(440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = await _open(tester, '/account', overrides: [
      profileProvider.overrideWith((ref) async => {'full_name': 'QA Client'}),
      isAdminProvider.overrideWithValue(false),
      userBonusProvider.overrideWith(
          (ref) async => const UserBonus(balance: 0, visitCount: 0)),
      currentTierProvider.overrideWith((ref) => const AsyncData(null)),
      myOrdersProvider.overrideWith((ref) async => []),
      locationsProvider
          .overrideWith((ref) async => [_linkedBranch, _pushkinBranch]),
    ]);
    expect(find.text('Not selected'), findsOneWidget);
    router.push('/locations');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Komitas'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Komitas'), findsOneWidget);
    expect(find.text('Pushkina'), findsNothing);
  });

  testWidgets(
      'Picking a salon from Profile returns to Profile with the selection',
      (tester) async {
    await _open(tester, '/profile', overrides: [
      locationsProvider.overrideWith((ref) async => [_linkedBranch]),
    ]);
    await tester.tap(find.text('Choose salon from profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Komitas'));
    await tester.pumpAndSettle();
    final profile = find.text('Choose salon from profile');
    expect(profile, findsOneWidget);
    final scope = ProviderScope.containerOf(tester.element(profile));
    expect(scope.read(selectedLocationProvider), _linkedBranch);
  });
}
