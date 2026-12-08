import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dudes_barber/core/locale/l10n_extension.dart';
import 'package:dudes_barber/core/locale/locale_provider.dart';
import 'package:dudes_barber/core/router/app_router.dart';
import 'package:dudes_barber/features/auth/domain/auth_provider.dart';
import 'package:dudes_barber/features/booking/domain/booking_models.dart';
import 'package:dudes_barber/features/booking/domain/booking_provider.dart';
import 'package:dudes_barber/features/booking/ui/my_bookings_screen.dart';
import 'package:dudes_barber/features/bonuses/domain/bonus_models.dart';
import 'package:dudes_barber/features/bonuses/domain/bonus_provider.dart';
import 'package:dudes_barber/features/locations/domain/location_provider.dart';
import 'package:dudes_barber/features/notifications/domain/notification_models.dart';
import 'package:dudes_barber/features/notifications/domain/notification_provider.dart';
import 'package:dudes_barber/features/shop/domain/shop_models.dart';
import 'package:dudes_barber/features/shop/domain/shop_provider.dart';
import 'package:dudes_barber/l10n/app_localizations.dart';
import 'package:dudes_barber/theme/app_theme.dart';
import 'package:dudes_barber/widgets/dudes_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _id = '00000000-0000-4000-8000-000000000001';
const _timestamp = '2026-12-08T11:30:00+04:00';
const _name = 'Ալեքսանդր Մկրտչյան Հովհաննիսյան';
const _title = 'Մազերի և մորուքի ամբողջական խնամք';
const _email = 'layout-test@example.invalid';
const _price = 125000.0;
const _branch = LocationModel(
  id: _id,
  name: 'Komitas',
  address: 'Կոմիտասի պողոտա 2',
  city: 'Երևան',
  altegioBranchId: 1,
);
const _service = ServiceModel(
  altegioId: 1,
  name: _title,
  durationMinutes: 60,
  price: _price,
);
const _staff = StaffModel(altegioId: 1, name: _name, specialization: _title);
const _product = Product(id: _id, name: _title, price: _price, stock: 3);

final _tables = <String, Map<String, Object?>>{
  'profiles': {
    'full_name': _name,
    'phone': '+37400000000',
    'bonus_balance': _price,
    'visit_count': 12
  },
  'locations': {
    'name': _branch.name,
    'address': _branch.address,
    'city': _branch.city,
    'altegio_branch_id': 1,
    'is_active': true
  },
  'app_settings': {'cancel_before_minutes': 120},
  'loyalty_tiers': {
    'name': 'Silver',
    'name_hy': 'Արծաթե անդամակցության մակարդակ',
    'name_ru': 'Серебряный уровень лояльности',
    'name_en': 'Silver membership level',
    'min_visits': 0,
    'bonus_percent': 15,
    'color': '#C0C0C0',
    'sort_order': 1,
    'description': _title,
  },
  'bonus_transactions': {
    'amount': _price,
    'type': 'visit',
    'description': _title,
    'profiles': {'full_name': _name}
  },
  'bookings': {
    'datetime': _timestamp,
    'service_name': _title,
    'staff_name': _name,
    'price': _price,
    'status': 'confirmed'
  },
  'product_categories': {
    'name': 'Hair and beard styling products',
    'name_hy': _title,
    'name_ru': 'Средства для укладки волос и бороды',
    'name_en': 'Hair and beard styling products'
  },
  'products': {
    'name': _title,
    'category_id': _id,
    'description': _title,
    'is_active': true,
    'price': _price,
    'stock': 3
  },
  'orders': {
    'total': _price,
    'status': 'pending',
    'phone': '+37400000000',
    'note': _title,
    'order_items': [
      {'id': _id, 'product_name': _title, 'price': _price, 'quantity': 1}
    ],
  },
  'notifications': {
    'title': _title,
    'body': _title,
    'type': 'bonus',
    'is_read': false
  },
  'campaigns': {
    'title': _title,
    'body': _title,
    'status': 'draft',
    'filter_language': 'hy'
  },
  'dudes_campaign_delivery_totals': {
    'campaign_id': _id,
    'audience': 3,
    'accepted_push_batches': 2
  },
  'reminder_configs': {
    'title': _title,
    'body': _title,
    'offset_minutes': 120,
    'language': 'hy',
    'is_active': true
  },
};

Iterable<String> _paths(Iterable<RouteBase> routes) sync* {
  for (final route in routes) {
    if (route is GoRoute) yield route.path;
    yield* _paths(route.routes);
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 300));
}

// Use the four static or variable Google Fonts TTFs named by family below.
const _fontDir = String.fromEnvironment('LAYOUT_TEST_FONTS');
const _captureDir = String.fromEnvironment('LAYOUT_TEST_CAPTURE');

Future<void> _capture(WidgetTester tester, GlobalKey boundary, String variant,
    String path) async {
  if (_captureDir.isEmpty) return;
  final name = path.substring(1).replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  await tester.runAsync(() async {
    final box =
        boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await box.toImage();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final directory = Directory('$_captureDir/$variant')
        ..createSync(recursive: true);
      File('${directory.path}/$name.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  // Jump in viewport-sized increments so lazy list rows are laid out.
  for (var pass = 0; pass < 12; pass++) {
    var moved = false;
    for (final scrollable in tester
        .stateList<ScrollableState>(
          find.byType(Scrollable, skipOffstage: false),
        )
        .toList()) {
      final position = scrollable.position;
      if (position.axis != Axis.vertical ||
          !position.hasContentDimensions ||
          position.pixels >= position.maxScrollExtent) {
        continue;
      }
      final next = position.pixels + position.viewportDimension * .8;
      position.jumpTo(next.clamp(0, position.maxScrollExtent).toDouble());
      moved = true;
    }
    if (!moved) break;
    await tester.pump();
  }
}

void main() {
  if (_fontDir.isEmpty) {
    test('Localized layout with Google Fonts', () {},
        skip: 'Pass --dart-define=LAYOUT_TEST_FONTS with the four font files');
    return;
  }
  TestWidgetsFlutterBinding.ensureInitialized();
  final manifest = <String, Object?>{};
  final testFonts = <String, ByteData>{};
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting();
    GoogleFonts.config.allowRuntimeFetching = false;
    final icons =
        File('build/unit_test_assets/fonts/MaterialIcons-Regular.otf');
    await ui.loadFontFromList(icons.readAsBytesSync(),
        fontFamily: 'MaterialIcons');
    final manifestBytes =
        File('build/unit_test_assets/AssetManifest.bin').readAsBytesSync();
    manifest.addAll(Map<String, Object?>.from(const StandardMessageCodec()
        .decodeMessage(ByteData.sublistView(manifestBytes)) as Map));
    for (final family in [
      'Manrope',
      'Oswald',
      'JetBrainsMono',
      'NotoSansArmenian'
    ]) {
      for (final weight in [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        'ExtraBold'
      ]) {
        final name = '$family-$weight.ttf';
        final font = File('$_fontDir/$family.ttf');
        testFonts[name] = ByteData.sublistView(font.readAsBytesSync());
        manifest[name] = [
          {'asset': name}
        ];
      }
    }

    await Supabase.initialize(
      url: 'https://layout-fixture.example.invalid',
      publishableKey: 'layout-fixture',
      httpClient: MockClient((request) async {
        final resource = request.url.pathSegments.last;
        final payload = switch (resource) {
          'get_dudes_campaign_audience' => {
              'matching_clients': 3,
              'push_recipients': 2
            },
          'altegio-records' || 'altegio-admin-visits' => {'data': []},
          _ => [
              if (_tables.containsKey(resource))
                {
                  'id': _id,
                  'user_id': _id,
                  'created_at': _timestamp,
                  ..._tables[resource]!
                },
            ],
        };
        final accept = request.headers.entries
            .where((entry) => entry.key.toLowerCase() == 'accept')
            .map((entry) => entry.value)
            .firstOrNull;
        final body =
            payload is List && accept == 'application/vnd.pgrst.object+json'
                ? payload.firstOrNull
                : payload;
        return http.Response(jsonEncode(body), 200,
            headers: {'content-type': 'application/json'}, request: request);
      }),
    );
  });
  tearDownAll(() => Supabase.instance.dispose());

  for (final locale in AppLocalizations.supportedLocales) {
    final language = locale.languageCode;
    for (final (width, scale, brightness) in [
      (320.0, 1.3, Brightness.dark),
      (390.0, 1.0, Brightness.light),
    ]) {
      testWidgets('$language · $width pt · text $scale · ${brightness.name}',
          (tester) async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMessageHandler('flutter/assets', (message) async {
          final asset = utf8.decode(message!.buffer
              .asUint8List(message.offsetInBytes, message.lengthInBytes));
          if (asset == 'AssetManifest.bin') {
            return const StandardMessageCodec().encodeMessage(manifest);
          }
          if (testFonts.containsKey(asset)) return testFonts[asset];
          final file = File('build/unit_test_assets/$asset');
          return file.existsSync()
              ? ByteData.sublistView(file.readAsBytesSync())
              : null;
        });
        SharedPreferences.setMockInitialValues(
            {'preferred_language': language});
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, width == 320 ? 640 : 844);
        tester.view.padding = const FakeViewPadding(top: 54, bottom: 34);
        tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 34);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewPadding);
        addTearDown(tester.view.resetViewInsets);

        final failures = <String>[];
        final previousErrorHandler = FlutterError.onError;
        FlutterError.onError = (details) {
          final location = RegExp(r'file:///[^)\s]+\.dart:\d+:\d+')
              .firstMatch(details.toString())
              ?.group(0);
          failures.add(details.exceptionAsString().split('\n').first +
              (location == null ? '' : ' $location'));
        };
        try {
          final completed = <String>{};
          final captureKey = GlobalKey();
          final variant = '$language-${width.toInt()}';
          for (final authenticated in [false, true]) {
            var showUpcoming = true;
            final scope = ProviderContainer(overrides: [
              isAuthenticatedProvider.overrideWithValue(authenticated),
              isAdminProvider.overrideWithValue(authenticated),
              currentUserProvider.overrideWithValue(authenticated
                  ? const User(
                      id: _id,
                      appMetadata: {},
                      userMetadata: {},
                      aud: 'authenticated',
                      createdAt: _timestamp,
                      email: _email)
                  : null),
              selectedLocationProvider.overrideWith((ref) => _branch),
              userBonusProvider.overrideWith((ref) async =>
                  const UserBonus(balance: _price, visitCount: 12)),
              bonusTransactionsProvider.overrideWith((ref) async => [
                    BonusTransaction(
                        id: _id,
                        amount: _price,
                        type: 'earned',
                        description: _title,
                        createdAt: DateTime.parse(_timestamp)),
                  ]),
              notificationsProvider.overrideWith((ref) async => [
                    AppNotification(
                        id: _id,
                        title: _title,
                        body: _title,
                        type: 'bonus',
                        data: const {},
                        isRead: false,
                        createdAt: DateTime.parse(_timestamp)),
                  ]),
              myOrdersProvider.overrideWith((ref) async => [
                    Order.fromJson({
                      'id': _id,
                      'created_at': _timestamp,
                      ..._tables['orders']!
                    }),
                  ]),
              altegioServicesProvider.overrideWith((ref, id) async => [
                    const ServiceCategoryModel(
                        id: 1, name: "Hair", services: [_service]),
                  ]),
              altegioStaffProvider
                  .overrideWith((ref, params) async => [_staff]),
              altegioSlotsProvider.overrideWith((ref, params) async => [
                    const TimeSlotModel(
                        time: '16:40', datetime: '2027-01-30T16:40:00+04:00'),
                  ]),
              myBookingsProvider.overrideWith((ref) async => [
                    if (showUpcoming)
                      AltegioRecord.fromLocalDb({
                        'id': _id,
                        'location_id': _id,
                        'altegio_record_id': 1,
                        'datetime': DateTime.now()
                            .add(const Duration(days: 2))
                            .toIso8601String(),
                        'service_name': _title,
                        'staff_name': _name,
                        'price': _price,
                        'status': 'confirmed',
                        'locations': {
                          'altegio_branch_id': 1,
                          'address': _branch.address
                        },
                      }),
                  ]),
            ]);
            final router = scope.read(appRouterProvider);
            const authPaths = {
              '/splash',
              '/onboarding',
              '/login',
              '/register',
              '/verify-email',
              '/forgot-password'
            };
            final routes = _paths(router.configuration.routes)
                .where((path) => authPaths.contains(path) != authenticated);
            if (authenticated) {
              scope.read(cartProvider.notifier).add(_product);
              scope.read(bookingDraftProvider)
                ..selectedService = _service
                ..selectedStaff = _staff
                ..selectedDate = DateTime(2027, 1, 30)
                ..selectedTime = '16:40'
                ..selectedDatetime = '2027-01-30T16:40:00+04:00';
            }
            router.go(authenticated ? '/home' : '/splash');
            await tester.pumpWidget(UncontrolledProviderScope(
              container: scope,
              child: Consumer(
                  builder: (context, ref, _) => MaterialApp.router(
                        routerConfig: router,
                        locale: ref.watch(localeProvider),
                        localizationsDelegates:
                            AppLocalizations.localizationsDelegates,
                        supportedLocales: AppLocalizations.supportedLocales,
                        theme: brightness == Brightness.dark
                            ? AppTheme.dark
                            : AppTheme.light,
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(textScaler: TextScaler.linear(scale)),
                          child:
                              RepaintBoundary(key: captureKey, child: child!),
                        ),
                      )),
            ));
            for (final pattern in routes) {
              final path = pattern == '/my-bookings/:id'
                  ? '/my-bookings/1'
                  : pattern.replaceAll(':id', _id);
              final extra = switch (path) {
                '/verify-email' => _email,
                '/booking/success' => {
                    'service': _title,
                    'staff': _name,
                    'datetime': '2027-01-30T16:40:00+04:00',
                    'address': _branch.address,
                    'price': _price,
                  },
                _ => null,
              };
              final errorCount = failures.length;
              router.go(path, extra: extra);
              await _settle(tester);
              expect(router.routeInformationProvider.value.uri.path, path);
              final screenContext = tester.element(find.byType(Scaffold).first);
              expect(
                  Localizations.localeOf(screenContext).languageCode, language);
              if (path == '/home') {
                final l10n = screenContext.l10n;
                for (final label in [
                  l10n.tabHome,
                  l10n.tabBooking,
                  l10n.tabShop,
                  l10n.tabBonuses,
                  l10n.tabProfile
                ]) {
                  final candidates = tester
                      .widgetList<Text>(find.text(label))
                      .where((text) =>
                          text.maxLines == 1 && text.softWrap == false);
                  expect(candidates, isNotEmpty, reason: label);
                }
                expect(
                    find.text(DateFormat('EEEE, d MMMM', language)
                        .format(DateTime.now()
                            .toUtc()
                            .add(const Duration(hours: 4)))
                        .toUpperCase()),
                    findsOneWidget);
                expect(tester.getTopLeft(find.byType(DudesAppBar)).dy, 0);
                expect(tester.getTopLeft(find.byType(Image).first).dy,
                    greaterThanOrEqualTo(54));
              }
              await _capture(tester, captureKey, variant, pattern);
              if (path == '/home') {
                showUpcoming = false;
                scope.invalidate(myBookingsProvider);
                await _settle(tester);
                expect(find.text(screenContext.l10n.homeBookButton),
                    findsOneWidget);
                await _capture(tester, captureKey, variant, '/home/empty');
                await _scrollToEnd(tester);
                showUpcoming = true;
                scope.invalidate(myBookingsProvider);
                await _settle(tester);
                completed.add('/home#empty');
              }
              if (path == '/onboarding') {
                for (final (page, heading) in [
                  (2, screenContext.l10n.onboardingSlide2Title),
                  (3, screenContext.l10n.onboardingSlide3Title),
                ]) {
                  final next =
                      find.text(screenContext.l10n.onboardingButtonNext);
                  await tester.tap(next);
                  await _settle(tester);
                  expect(find.text(heading.toUpperCase()), findsOneWidget);
                  await _capture(
                      tester, captureKey, variant, '/onboarding/page$page');
                  await _scrollToEnd(tester);
                  completed.add('/onboarding#$page');
                }
              }
              if (path == '/booking') {
                final l10n = screenContext.l10n;
                for (final (label, stage, title) in [
                  (_branch.name, 'service', l10n.stepTitleService),
                  (_service.name, 'staff', l10n.stepTitleBarber),
                  (_staff.name, 'time', l10n.stepTitleTime),
                  ('16:40', 'slot', l10n.stepTitleTime),
                  (
                    l10n.bookingStepNextButton,
                    'confirmation',
                    l10n.stepTitleConfirm
                  ),
                ]) {
                  final target = find.text(label).first;
                  expect(target, findsOneWidget, reason: stage);
                  await tester.ensureVisible(target);
                  await tester.tap(target);
                  await _settle(tester);
                  expect(find.text(title.toUpperCase()), findsOneWidget,
                      reason: stage);
                  await _capture(
                      tester, captureKey, variant, '/booking/$stage');
                  completed.add('/booking#$stage');
                }
              }
              if (failures.length == errorCount) await _scrollToEnd(tester);
              final inputs = find.byType(EditableText);
              if (inputs.evaluate().isNotEmpty &&
                  failures.length == errorCount) {
                final input = inputs.first;
                await tester.ensureVisible(input);
                await tester.showKeyboard(input);
                tester.view.viewInsets = const FakeViewPadding(bottom: 285);
                tester.view.padding = const FakeViewPadding(top: 54);
                await _settle(tester);
                if (failures.length == errorCount) await _scrollToEnd(tester);
                if (failures.length > errorCount) {
                  await _capture(
                      tester, captureKey, variant, '$pattern/keyboard');
                }
                FocusManager.instance.primaryFocus?.unfocus();
                tester.testTextInput.hide();
                tester.view.resetViewInsets();
                tester.view.padding =
                    const FakeViewPadding(top: 54, bottom: 34);
                await _settle(tester);
              }
              for (var index = errorCount; index < failures.length; index++) {
                failures[index] = '$path: ${failures[index].split('\n').first}';
              }
              completed.add(pattern);
              if (path == '/splash') {
                await tester.pump(const Duration(seconds: 2));
              }
            }
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
            router.dispose();
            scope.dispose();
          }
          debugPrint(
              'Layout audit: ${completed.length} routes and steps in $language at $width pt');
          expect(failures.toSet(), isEmpty);
        } finally {
          FlutterError.onError = previousErrorHandler;
        }
      });
    }
  }
}
