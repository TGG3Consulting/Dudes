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
    required String title,
    required String body,
  }) {
    return send(
      userId: userId,
      title: title,
      body: body,
      type: 'order_status',
      data: {'route': '/orders/$orderId', 'order_id': orderId},
    );
  }

  static Future<void> sendBookingReminder({
    required String userId,
    required String bookingId,
    required String title,
    required String body,
  }) {
    return send(
      userId: userId,
      title: title,
      body: body,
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

}
