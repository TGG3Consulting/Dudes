import 'package:supabase_flutter/supabase_flutter.dart';

/// Calls the `send-notification` Edge Function.
/// Only authenticated users (admin) should call this.
class PushNotificationSender {
  static Future<void> send({
    required String userId, // UUID or 'all'
    required String title,
    required String body,
    required String type, // booking_reminder, order_status, promo, bonus, system
    Map<String, dynamic>? data,
  }) async {
    await Supabase.instance.client.functions.invoke(
      'send-notification',
      body: {
        'user_id': userId,
        'title': title,
        'body': body,
        'type': type,
        if (data != null) 'data': data,
      },
    );
  }

  static Future<void> sendOrderStatusUpdate({
    required String userId,
    required String orderId,
    required String status,
  }) {
    final statusLabel = _statusLabel(status);
    return send(
      userId: userId,
      title: 'Статус заказа обновлён',
      body: 'Ваш заказ $statusLabel',
      type: 'order_status',
      data: {'route': '/orders/$orderId', 'order_id': orderId},
    );
  }

  static Future<void> sendBookingReminder({
    required String userId,
    required String bookingId,
    required String serviceName,
    required String datetime,
  }) {
    return send(
      userId: userId,
      title: 'Напоминание о записи',
      body: '$serviceName — $datetime',
      type: 'booking_reminder',
      data: {'route': '/my-bookings/$bookingId', 'booking_id': bookingId},
    );
  }

  static Future<void> sendPromo({
    required String title,
    required String body,
    String? route,
  }) {
    return send(
      userId: 'all',
      title: title,
      body: body,
      type: 'promo',
      data: {if (route != null) 'route': route},
    );
  }

  static String _statusLabel(String status) {
    switch (status) {
      case 'confirmed':  return 'подтверждён';
      case 'shipped':    return 'передан в доставку';
      case 'delivered':  return 'доставлен';
      case 'cancelled':  return 'отменён';
      default:           return status;
    }
  }
}
