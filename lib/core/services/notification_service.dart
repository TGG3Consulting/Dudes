import 'package:go_router/go_router.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../config/app_config.dart';

class NotificationService {
  static GoRouter? _router;

  static Future<void> initialize() async {
    OneSignal.initialize(AppConfig.oneSignalAppId);

    // Show notification while app is in foreground
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.notification.display();
    });

    // Navigate on tap
    OneSignal.Notifications.addClickListener(_onNotificationClick);
  }

  static Future<void> requestPermission() async {
    await OneSignal.Notifications.requestPermission(true);
  }

  /// Call after user signs in — links OneSignal subscription to our user ID.
  static Future<void> setUser(String userId) async {
    await OneSignal.login(userId);
  }

  /// Call on sign out.
  static Future<void> clearUser() async {
    await OneSignal.logout();
  }

  /// Store router reference so click handler can navigate.
  static void setRouter(GoRouter router) {
    _router = router;
  }

  static void _onNotificationClick(OSNotificationClickEvent event) {
    final data = event.notification.additionalData;
    final route = data?['route'] as String?;
    if (route != null && _router != null) {
      _router!.push(route);
    }
  }
}
