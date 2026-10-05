import '../../shop/domain/shop_models.dart';

class ClientBooking {
  final String id;
  final String? serviceName;
  final String? staffName;
  final DateTime datetime;
  final int durationMinutes;
  final double price;
  final String status;

  const ClientBooking({
    required this.id,
    this.serviceName,
    this.staffName,
    required this.datetime,
    required this.durationMinutes,
    required this.price,
    required this.status,
  });

  String get timeLabel {
    final h = datetime.hour.toString().padLeft(2, '0');
    final m = datetime.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  factory ClientBooking.fromJson(Map<String, dynamic> json) => ClientBooking(
        id: json['id'] as String,
        serviceName: json['service_name'] as String?,
        staffName: json['staff_name'] as String?,
        datetime: DateTime.parse(json['datetime'] as String),
        durationMinutes: json['duration_minutes'] as int? ?? 0,
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        status: json['status'] as String? ?? 'pending',
      );
}

class AdminClient {
  final String id;
  final String? fullName;
  final String? phone;
  final double bonusBalance;
  final int visitCount;
  final String? altegioClientId;
  final DateTime createdAt;

  const AdminClient({
    required this.id,
    this.fullName,
    this.phone,
    required this.bonusBalance,
    required this.visitCount,
    this.altegioClientId,
    required this.createdAt,
  });

  String get displayName => fullName?.isNotEmpty == true ? fullName! : phone ?? 'Клиент';

  factory AdminClient.fromJson(Map<String, dynamic> json) => AdminClient(
        id: json['id'] as String,
        fullName: json['full_name'] as String?,
        phone: json['phone'] as String?,
        bonusBalance: (json['bonus_balance'] as num?)?.toDouble() ?? 0.0,
        visitCount: json['visit_count'] as int? ?? 0,
        altegioClientId: json['altegio_client_id']?.toString(),
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class VisitHistoryEntry {
  final String id;
  final String userId;
  final String? clientName;
  final String? clientPhone;
  final double amount;
  final String? serviceName;
  final DateTime createdAt;

  const VisitHistoryEntry({
    required this.id,
    required this.userId,
    this.clientName,
    this.clientPhone,
    required this.amount,
    this.serviceName,
    required this.createdAt,
  });

  String get dateLabel {
    final d = createdAt;
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
  }

  String get timeLabel {
    final d = createdAt;
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  String get displayName => clientName?.isNotEmpty == true
      ? clientName!
      : clientPhone ?? 'Клиент';

  factory VisitHistoryEntry.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>?;
    return VisitHistoryEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      clientName: profile?['full_name'] as String?,
      clientPhone: profile?['phone'] as String?,
      amount: (json['amount'] as num).toDouble(),
      serviceName: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class AdminOrder {
  final String id;
  final String? userId;
  final String status;
  final double total;
  final String? phone;
  final String? note;
  final DateTime createdAt;
  final List<OrderItem> items;

  const AdminOrder({
    required this.id,
    this.userId,
    required this.status,
    required this.total,
    required this.createdAt,
    this.phone,
    this.note,
    this.items = const [],
  });

  String get statusLabel => Order(
        id: id,
        status: status,
        total: total,
        createdAt: createdAt,
      ).statusLabel;

  factory AdminOrder.fromJson(Map<String, dynamic> json) => AdminOrder(
        id: json['id'] as String,
        userId: json['user_id'] as String?,
        status: json['status'] as String,
        total: (json['total'] as num).toDouble(),
        phone: json['phone'] as String?,
        note: json['note'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        items: (json['order_items'] as List<dynamic>?)
                ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
