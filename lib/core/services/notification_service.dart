import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../config/app_config.dart';

class NotificationService {
  static GoRouter? _router;

  static Future<void> initialize() async {
    if (kIsWeb) return;

    OneSignal.initialize(AppConfig.oneSignalAppId);

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.notification.display();
    });

    OneSignal.Notifications.addClickListener(_onNotificationClick);
  }

  static Future<void> requestPermission() async {
    if (kIsWeb) return;
    await OneSignal.Notifications.requestPermission(true);
  }

  /// Call after user signs in — links OneSignal subscription to our user ID.
  static Future<void> setUser(String userId) async {
    if (kIsWeb) return;
    await OneSignal.login(userId);
  }

  /// Call on sign out.
  static Future<void> clearUser() async {
    if (kIsWeb) return;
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
