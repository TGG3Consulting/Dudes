import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_metrics.dart';
import '../../theme/app_text.dart';
import '../locale/l10n_extension.dart';

import '../../features/auth/ui/splash_screen.dart';
import '../../features/auth/ui/onboarding_screen.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/auth/ui/register_screen.dart';
import '../../features/auth/ui/email_verification_screen.dart';
import '../../features/auth/ui/forgot_password_screen.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/booking/domain/booking_models.dart';
import '../../features/booking/domain/booking_provider.dart';
import '../../features/locations/ui/location_picker_screen.dart';
import '../../features/booking/ui/booking_flow_screen.dart';
import '../../features/booking/ui/barber_selection_screen.dart';
import '../../features/booking/ui/date_time_picker_screen.dart';
import '../../features/booking/ui/booking_confirmation_screen.dart';
import '../../features/booking/ui/booking_success_screen.dart';
import '../../features/booking/ui/my_bookings_screen.dart';
import '../../features/booking/ui/booking_detail_screen.dart';
import '../../features/shop/catalog/ui/shop_home_screen.dart';
import '../../features/shop/catalog/ui/product_list_screen.dart';
import '../../features/shop/catalog/ui/product_detail_screen.dart';
import '../../features/shop/cart/ui/cart_screen.dart';
import '../../features/shop/checkout/ui/checkout_screen.dart';
import '../../features/shop/checkout/ui/order_success_screen.dart';
import '../../features/shop/checkout/ui/order_history_screen.dart';
import '../../features/shop/checkout/ui/order_detail_screen.dart';
import '../../features/bonuses/ui/bonuses_screen.dart';
import '../../features/bonuses/ui/loyalty_tiers_screen.dart';
import '../../features/profile/ui/profile_screen.dart';
import '../../features/profile/ui/edit_profile_screen.dart';
import '../../features/profile/ui/change_password_screen.dart';
import '../../features/profile/ui/settings_screen.dart';
import '../../features/profile/ui/notification_center_screen.dart';
import '../../features/admin/ui/admin_dashboard_screen.dart';
import '../../features/admin/users/ui/clients_list_screen.dart';
import '../../features/admin/users/ui/client_detail_screen.dart';
import '../../features/admin/users/ui/bonus_adjustment_screen.dart';
import '../../features/admin/visits/ui/visits_history_screen.dart';
import '../../features/admin/orders/ui/admin_orders_screen.dart';
import '../../features/admin/orders/ui/admin_order_detail_screen.dart';
import '../../features/admin/shop_mgmt/ui/admin_products_screen.dart';
import '../../features/admin/shop_mgmt/ui/product_form_screen.dart';
import '../../features/admin/shop_mgmt/ui/product_categories_screen.dart';
import '../../features/admin/campaigns/ui/campaigns_list_screen.dart';
import '../../features/admin/campaigns/ui/campaign_stats_screen.dart';
import '../../features/admin/campaigns/ui/create_campaign_screen.dart';
import '../../features/admin/reminders/ui/reminder_settings_screen.dart';
import '../../features/admin/reminders/ui/reminder_form_screen.dart';
import '../../features/admin/locations/ui/admin_locations_screen.dart';
import '../../features/admin/locations/ui/location_form_screen.dart';
import '../../features/admin/loyalty/ui/loyalty_tiers_admin_screen.dart';
import '../../features/admin/loyalty/ui/loyalty_tier_form_screen.dart';
import '../../features/admin/settings/ui/app_settings_screen.dart';
import '../../features/auth/domain/auth_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final shellNavigatorKey = GlobalKey<NavigatorState>();
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  final isAdmin = ref.watch(isAdminProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final path = state.matchedLocation;
      if (path == '/') return '/splash';
      const authRoutes = ['/splash', '/onboarding', '/login', '/register', '/verify-email', '/forgot-password'];
      final isAuthRoute = authRoutes.any((r) => path == r || path.startsWith('$r/'));

      if (!isAuthenticated && !isAuthRoute) return '/login';
      if (isAuthenticated && (path == '/login' || path == '/register')) return '/home';
      if (path.startsWith('/admin') && !isAdmin) return '/home';
      return null;
    },
    routes: [
      // Auth screens — без tab bar
      GoRoute(path: '/splash',          builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding',      builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login',           builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register',        builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/verify-email',    builder: (_, state) => EmailVerificationScreen(email: state.extra as String? ?? '')),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),

      // Все остальные экраны — внутри ShellRoute (tab bar виден всегда)
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => NavigatorPopHandler<Object?>(
          onPopWithResult: (result) =>
              shellNavigatorKey.currentState?.maybePop(result),
          child: MainShell(child: child),
        ),
        routes: [
          // Основные вкладки
          GoRoute(path: '/home',    builder: (_, __) => const HomeScreen()),
          GoRoute(
            path: '/booking',
            builder: (_, state) {
              final extra = state.extra as Map<String, dynamic>?;
              final recordId = extra?['rescheduleRecordId'] as int?;
              final flow = BookingFlowScreen(
                rescheduleRecordId: recordId,
                rescheduleLocationId: extra?['rescheduleLocationId'] as String?,
              );
              if (recordId == null) return flow;
              return ProviderScope(
                key: ValueKey(recordId),
                overrides: [bookingDraftProvider.overrideWith((ref) => BookingDraft())],
                child: flow,
              );
            },
          ),
          GoRoute(path: '/shop',    builder: (_, __) => const ShopHomeScreen()),
          GoRoute(path: '/bonuses', builder: (_, __) => const BonusesScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),

          // Вспомогательные
          GoRoute(path: '/location-picker', builder: (_, __) => const LocationPickerScreen()),
          GoRoute(path: '/locations',       builder: (_, __) => const LocationPickerScreen()),

          // Запись
          GoRoute(path: '/booking/barber',   builder: (_, __) => const BarberSelectionScreen()),
          GoRoute(path: '/booking/datetime', builder: (_, __) => const DateTimePickerScreen()),
          GoRoute(path: '/booking/confirm',  builder: (_, __) => const BookingConfirmationScreen()),
          GoRoute(
            path: '/booking/success',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>? ?? {};
              return BookingSuccessScreen(
                serviceName: extra['service'] as String? ?? '',
                staffName: extra['staff'] as String? ?? '',
                datetime: extra['datetime'] as String? ?? '',
                address: extra['address'] as String?,
                price: (extra['price'] as num?)?.toDouble(),
              );
            },
          ),
          GoRoute(path: '/my-bookings', builder: (_, __) => const MyBookingsScreen()),
          GoRoute(
            path: '/my-bookings/:id',
            builder: (_, state) => BookingDetailScreen(id: state.pathParameters['id']!),
          ),

          // Магазин
          GoRoute(
            path: '/shop/category/:id',
            builder: (_, state) => ProductListScreen(
              categoryId: state.pathParameters['id']!,
              categoryName: state.extra as String?,
            ),
          ),
          GoRoute(
            path: '/shop/product/:id',
            builder: (_, state) => ProductDetailScreen(productId: state.pathParameters['id']!),
          ),
          GoRoute(path: '/cart',          builder: (_, __) => const CartScreen()),
          GoRoute(path: '/checkout',      builder: (_, __) => const CheckoutScreen()),
          GoRoute(path: '/order/success', builder: (_, __) => const OrderSuccessScreen()),
          GoRoute(path: '/orders',        builder: (_, __) => const OrderHistoryScreen()),
          GoRoute(
            path: '/orders/:id',
            builder: (_, state) => OrderDetailScreen(orderId: state.pathParameters['id']!),
          ),

          // Бонусы / Профиль
          GoRoute(path: '/bonuses/tiers',    builder: (_, __) => const LoyaltyTiersScreen()),
          GoRoute(path: '/profile/edit',     builder: (_, __) => const EditProfileScreen()),
          GoRoute(path: '/profile/password', builder: (_, __) => const ChangePasswordScreen()),
          GoRoute(path: '/profile/settings', builder: (_, __) => const SettingsScreen()),
          GoRoute(path: '/notifications',    builder: (_, __) => const NotificationCenterScreen()),

          // Админ
          GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
          GoRoute(path: '/admin/clients', builder: (_, __) => const ClientsListScreen()),
          GoRoute(
            path: '/admin/clients/:id',
            builder: (_, state) => ClientDetailScreen(clientId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/admin/clients/:id/bonus',
            builder: (_, state) => BonusAdjustmentScreen(clientId: state.pathParameters['id']!),
          ),
          GoRoute(path: '/admin/visits',         builder: (_, __) => const VisitsHistoryScreen()),
          GoRoute(path: '/admin/orders',         builder: (_, __) => const AdminOrdersScreen()),
          GoRoute(
            path: '/admin/orders/:id',
            builder: (_, state) => AdminOrderDetailScreen(orderId: state.pathParameters['id']!),
          ),
          GoRoute(path: '/admin/products',     builder: (_, __) => const AdminProductsScreen()),
          GoRoute(path: '/admin/products/new', builder: (_, __) => const ProductFormScreen()),
          GoRoute(
            path: '/admin/products/:id',
            builder: (_, state) => ProductFormScreen(productId: state.pathParameters['id']),
          ),
          GoRoute(path: '/admin/categories',    builder: (_, __) => const ProductCategoriesScreen()),
          GoRoute(path: '/admin/campaigns',     builder: (_, __) => const CampaignsListScreen()),
          GoRoute(path: '/admin/campaigns/new', builder: (_, __) => const CreateCampaignScreen()),
          GoRoute(
            path: '/admin/campaigns/:id/stats',
            builder: (_, state) => CampaignStatsScreen(
              campaignId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/admin/campaigns/:id',
            builder: (_, state) => CreateCampaignScreen(campaignId: state.pathParameters['id']),
          ),
          GoRoute(path: '/admin/reminders',     builder: (_, __) => const ReminderSettingsScreen()),
          GoRoute(path: '/admin/reminders/new', builder: (_, __) => const ReminderFormScreen()),
          GoRoute(
            path: '/admin/reminders/:id',
            builder: (_, state) => ReminderFormScreen(reminderId: state.pathParameters['id']),
          ),
          GoRoute(path: '/admin/locations',     builder: (_, __) => const AdminLocationsScreen()),
          GoRoute(path: '/admin/locations/new', builder: (_, __) => const LocationFormScreen()),
          GoRoute(
            path: '/admin/locations/:id',
            builder: (_, state) => LocationFormScreen(locationId: state.pathParameters['id']),
          ),
          GoRoute(path: '/admin/loyalty',     builder: (_, __) => const LoyaltyTiersAdminScreen()),
          GoRoute(path: '/admin/loyalty/new', builder: (_, __) => const LoyaltyTierFormScreen()),
          GoRoute(
            path: '/admin/loyalty/:id',
            builder: (_, state) => LoyaltyTierFormScreen(tierId: state.pathParameters['id']),
          ),
          GoRoute(path: '/admin/settings', builder: (_, __) => const AppSettingsScreen()),
        ],
      ),
    ],
  );
});

// SVG paths for tab icons (viewBox 0 0 24 24, stroke 1.5, round caps/joins)
const _kTabSvgs = [
  // 0 Главная
  '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M4 11l8-6.5 8 6.5" stroke="{{c}}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '<path d="M6 10v9h12v-9" stroke="{{c}}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '</svg>',
  // 1 Запись (scissors)
  '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
      '<circle cx="6" cy="18" r="2.5" stroke="{{c}}" stroke-width="1.5"/>'
      '<circle cx="6" cy="6" r="2.5" stroke="{{c}}" stroke-width="1.5"/>'
      '<path d="M20 4L8.3 15.7M14.6 14.6L20 20M8.3 8.3l3.3 3.3" stroke="{{c}}" stroke-width="1.5" stroke-linecap="round"/>'
      '</svg>',
  // 2 Магазин (bag)
  '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M5 8h14l-1.2 11.2a1.5 1.5 0 01-1.5 1.3H7.7a1.5 1.5 0 01-1.5-1.3z" stroke="{{c}}" stroke-width="1.5" stroke-linejoin="round"/>'
      '<path d="M9 8V6a3 3 0 016 0v2" stroke="{{c}}" stroke-width="1.5" stroke-linecap="round"/>'
      '</svg>',
  // 3 Бонусы
  '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
      '<circle cx="12" cy="12" r="8.5" stroke="{{c}}" stroke-width="1.5"/>'
      '<path d="M12 7.5v9M9.6 10h4.2a1.6 1.6 0 010 3.2h-3.6" stroke="{{c}}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
      '</svg>',
  // 4 Профиль
  '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M4.5 20c0-3.3 3.4-5 7.5-5s7.5 1.7 7.5 5" stroke="{{c}}" stroke-width="1.5" stroke-linecap="round"/>'
      '<circle cx="12" cy="8" r="3.8" stroke="{{c}}" stroke-width="1.5"/>'
      '</svg>',
];


class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final idx = _indexFor(location);
    final c = context.c;

    final labels = [
      context.l10n.tabHome,
      context.l10n.tabBooking,
      context.l10n.tabShop,
      context.l10n.tabBonuses,
      context.l10n.tabProfile,
    ];

    return Scaffold(
      body: child,
      bottomNavigationBar: _DudesTabBar(
        currentIndex: idx,
        onTap: (i) => _navigate(context, i),
        labels: labels,
        activeColor: c.accentInk,
        inactiveColor: c.inkFaint,
        borderColor: c.line,
        bgColor: c.bgBase,
      ),
    );
  }

  int _indexFor(String location) {
    if (location.startsWith('/booking') ||
        location.startsWith('/my-bookings') ||
        location == '/location-picker') return 1;
    if (location.startsWith('/shop') ||
        location.startsWith('/cart') ||
        location.startsWith('/checkout') ||
        location.startsWith('/orders') ||
        location.startsWith('/order')) return 2;
    if (location.startsWith('/bonuses')) return 3;
    if (location.startsWith('/profile') ||
        location.startsWith('/admin') ||
        location == '/notifications') return 4;
    return 0;
  }

  void _navigate(BuildContext context, int index) {
    const routes = ['/home', '/booking', '/shop', '/bonuses', '/profile'];
    context.go(routes[index]);
  }
}

class _DudesTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<String> labels;
  final Color activeColor;
  final Color inactiveColor;
  final Color borderColor;
  final Color bgColor;

  const _DudesTabBar({
    required this.currentIndex,
    required this.onTap,
    required this.labels,
    required this.activeColor,
    required this.inactiveColor,
    required this.borderColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 84 + bottom,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      padding: EdgeInsets.fromLTRB(AppSpace.space1, 10, AppSpace.space1, bottom),
      child: Row(
        children: List.generate(5, (i) {
          final active = i == currentIndex;
          final color = active ? activeColor : inactiveColor;
          final hex = '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
          final svg = _kTabSvgs[i].replaceAll('{{c}}', hex);
          return Expanded(
            child: Semantics(
              button: true,
              selected: active,
              label: labels[i],
              excludeSemantics: true,
              onTap: () => onTap(i),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.string(svg, width: 24, height: 24),
                    const SizedBox(height: 5),
                    SizedBox(
                      height: 22,
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            labels[i],
                            maxLines: 1,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: AppText.caption.copyWith(color: color),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
