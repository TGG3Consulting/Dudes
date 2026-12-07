class Campaign {
  final String? id;
  final String title;
  final String body;
  final String filterLanguage; // 'all' | 'hy' | 'ru' | 'en'
  final int filterMinVisits;
  final int? filterMaxVisits;
  final int filterMinBonus;
  final List<String>? filterUserIds;
  final String status; // 'draft' | 'sending' | 'sent' | 'failed'
  final int? recipientCount;
  final DateTime? sentAt;
  final DateTime? createdAt;

  const Campaign({
    this.id,
    required this.title,
    required this.body,
    this.filterLanguage = 'all',
    this.filterMinVisits = 0,
    this.filterMaxVisits,
    this.filterMinBonus = 0,
    this.filterUserIds,
    this.status = 'draft',
    this.recipientCount,
    this.sentAt,
    this.createdAt,
  });

  factory Campaign.empty() => const Campaign(title: '', body: '');

  factory Campaign.fromJson(Map<String, dynamic> json) => Campaign(
        id: json['id'] as String?,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        filterLanguage: json['filter_language'] as String? ?? 'all',
        filterMinVisits: json['filter_min_visits'] as int? ?? 0,
        filterMaxVisits: json['filter_max_visits'] as int?,
        filterMinBonus: json['filter_min_bonus'] as int? ?? 0,
        filterUserIds: (json['filter_user_ids'] as List?)?.cast<String>(),
        status: json['status'] as String? ?? 'draft',
        recipientCount: json['recipient_count'] as int?,
        sentAt: json['sent_at'] != null
            ? DateTime.tryParse(json['sent_at'] as String)
            : null,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'filter_language': filterLanguage,
        'filter_min_visits': filterMinVisits,
        'filter_max_visits': filterMaxVisits,
        'filter_min_bonus': filterMinBonus,
        'filter_user_ids': filterUserIds,
        'status': status,
      };

  Campaign copyWith({
    String? id,
    String? title,
    String? body,
    String? filterLanguage,
    int? filterMinVisits,
    int? filterMaxVisits,
    bool clearMaxVisits = false,
    int? filterMinBonus,
    String? status,
    int? recipientCount,
    DateTime? sentAt,
    DateTime? createdAt,
  }) =>
      Campaign(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        filterLanguage: filterLanguage ?? this.filterLanguage,
        filterMinVisits: filterMinVisits ?? this.filterMinVisits,
        filterMaxVisits:
            clearMaxVisits ? null : (filterMaxVisits ?? this.filterMaxVisits),
        filterMinBonus: filterMinBonus ?? this.filterMinBonus,
        filterUserIds: filterUserIds,
        status: status ?? this.status,
        recipientCount: recipientCount ?? this.recipientCount,
        sentAt: sentAt ?? this.sentAt,
        createdAt: createdAt ?? this.createdAt,
      );

  bool get isSent => status == 'sent';
  bool get isSending => status == 'sending';
  bool get isDraft => status == 'draft';
  bool get isFailed => status == 'failed';

  String get sentAtLabel {
    if (sentAt == null) return '';
    final d = sentAt!;
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final hour = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$day.$month.${d.year} · $hour:$min';
  }
}
