class ReminderConfig {
  final String? id;
  final int offsetMinutes;
  final String title;
  final String body;
  final String language; // 'all' | 'hy' | 'ru' | 'en'
  final bool isActive;
  final DateTime? createdAt;

  const ReminderConfig({
    this.id,
    required this.offsetMinutes,
    required this.title,
    required this.body,
    this.language = 'all',
    this.isActive = true,
    this.createdAt,
  });

  factory ReminderConfig.fromJson(Map<String, dynamic> json) => ReminderConfig(
        id: json['id'] as String?,
        offsetMinutes: json['offset_minutes'] as int? ?? 30,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        language: json['language'] as String? ?? 'all',
        isActive: json['is_active'] as bool? ?? true,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'offset_minutes': offsetMinutes,
        'title': title,
        'body': body,
        'language': language,
        'is_active': isActive,
      };

  /// Returns the offset as (days, hours, minutes) tuple.
  ({int days, int hours, int minutes}) get offsetParts {
    final total = offsetMinutes;
    final d = total ~/ (60 * 24);
    final h = (total % (60 * 24)) ~/ 60;
    final m = total % 60;
    return (days: d, hours: h, minutes: m);
  }

  ReminderConfig copyWith({
    String? id,
    int? offsetMinutes,
    String? title,
    String? body,
    String? language,
    bool? isActive,
    DateTime? createdAt,
  }) =>
      ReminderConfig(
        id: id ?? this.id,
        offsetMinutes: offsetMinutes ?? this.offsetMinutes,
        title: title ?? this.title,
        body: body ?? this.body,
        language: language ?? this.language,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );
}
