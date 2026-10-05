class LoyaltyTier {
  final String id;
  final String name;
  final String nameRu;
  final String nameHy;
  final String nameEn;
  final int minVisits;
  final double bonusPercent;
  final String? description;
  final String color;
  final int sortOrder;

  const LoyaltyTier({
    required this.id,
    required this.name,
    this.nameRu = '',
    this.nameHy = '',
    this.nameEn = '',
    required this.minVisits,
    required this.bonusPercent,
    this.description,
    required this.color,
    required this.sortOrder,
  });

  String localizedName(String languageCode) {
    switch (languageCode) {
      case 'hy':
        return nameHy.isNotEmpty ? nameHy : (nameRu.isNotEmpty ? nameRu : name);
      case 'en':
        return nameEn.isNotEmpty ? nameEn : (nameRu.isNotEmpty ? nameRu : name);
      default:
        return nameRu.isNotEmpty ? nameRu : name;
    }
  }

  factory LoyaltyTier.fromJson(Map<String, dynamic> json) => LoyaltyTier(
        id: json['id'] as String,
        name: json['name'] as String,
        nameRu: json['name_ru'] as String? ?? '',
        nameHy: json['name_hy'] as String? ?? '',
        nameEn: json['name_en'] as String? ?? '',
        minVisits: json['min_visits'] as int,
        bonusPercent: (json['bonus_percent'] as num).toDouble(),
        description: json['description'] as String?,
        color: json['color'] as String,
        sortOrder: json['sort_order'] as int,
      );
}

class BonusTransaction {
  final String id;
  final double amount;
  final String type;
  final String? description;
  final DateTime createdAt;

  const BonusTransaction({
    required this.id,
    required this.amount,
    required this.type,
    this.description,
    required this.createdAt,
  });

  bool get isPositive => amount >= 0;

  String get typeLabel {
    switch (type) {
      case 'earned':        return 'Начислено';
      case 'redeemed':      return 'Списано';
      case 'admin_adjustment': return 'Корректировка';
      case 'expired':       return 'Сгорело';
      default:              return type;
    }
  }

  factory BonusTransaction.fromJson(Map<String, dynamic> json) => BonusTransaction(
        id: json['id'] as String,
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String,
        description: json['description'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class UserBonus {
  final double balance;
  final int visitCount;

  const UserBonus({required this.balance, required this.visitCount});
}
