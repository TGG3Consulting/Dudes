class ProductCategory {
  final String id;
  final String name;
  final String nameRu;
  final String nameHy;
  final String nameEn;
  final String? imageUrl;
  final int sortOrder;

  const ProductCategory({
    required this.id,
    required this.name,
    this.nameRu = '',
    this.nameHy = '',
    this.nameEn = '',
    this.imageUrl,
    this.sortOrder = 0,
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

  factory ProductCategory.fromJson(Map<String, dynamic> json) => ProductCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        nameRu: json['name_ru'] as String? ?? '',
        nameHy: json['name_hy'] as String? ?? '',
        nameEn: json['name_en'] as String? ?? '',
        imageUrl: json['image_url'] as String?,
        sortOrder: json['sort_order'] as int? ?? 0,
      );
}

class Product {
  final String id;
  final String? categoryId;
  final String name;
  final String? description;
  final double price;
  final List<String> images;
  final int stock;
  final bool isActive;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.categoryId,
    this.description,
    this.images = const [],
    this.stock = 0,
    this.isActive = true,
  });

  bool get inStock => stock > 0;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        categoryId: json['category_id'] as String?,
        name: json['name'] as String,
        description: json['description'] as String?,
        price: (json['price'] as num).toDouble(),
        images: (json['images'] as List<dynamic>?)?.cast<String>() ?? [],
        stock: json['stock'] as int? ?? 0,
        isActive: json['is_active'] as bool? ?? true,
      );
}

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}

class Order {
  final String id;
  final String status;
  final double total;
  final String? phone;
  final String? note;
  final DateTime createdAt;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.status,
    required this.total,
    required this.createdAt,
    this.phone,
    this.note,
    this.items = const [],
  });

  String get statusLabel {
    switch (status) {
      case 'pending':    return 'Ожидает подтверждения';
      case 'confirmed':  return 'Подтверждён';
      case 'shipped':    return 'В пути';
      case 'delivered':  return 'Доставлен';
      case 'cancelled':  return 'Отменён';
      default:           return status;
    }
  }

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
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

class OrderItem {
  final String id;
  final String? productId;
  final String productName;
  final double price;
  final int quantity;

  const OrderItem({
    required this.id,
    required this.productName,
    required this.price,
    required this.quantity,
    this.productId,
  });

  double get subtotal => price * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: json['id'] as String,
        productId: json['product_id'] as String?,
        productName: json['product_name'] as String,
        price: (json['price'] as num).toDouble(),
        quantity: json['quantity'] as int,
      );
}
