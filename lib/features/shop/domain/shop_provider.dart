import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'shop_models.dart';

// ─── Catalog providers ───────────────────────────────────────────────────────

final productCategoriesProvider = FutureProvider<List<ProductCategory>>((ref) async {
  final data = await Supabase.instance.client
      .from('product_categories')
      .select()
      .order('sort_order');
  return (data as List).map((e) => ProductCategory.fromJson(e as Map<String, dynamic>)).toList();
});

final productsByCategoryProvider =
    FutureProvider.family<List<Product>, String>((ref, categoryId) async {
  final data = await Supabase.instance.client
      .from('products')
      .select()
      .eq('category_id', categoryId)
      .eq('is_active', true)
      .order('name');
  return (data as List).map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
});

final productProvider = FutureProvider.family<Product?, String>((ref, id) async {
  final data = await Supabase.instance.client
      .from('products')
      .select()
      .eq('id', id)
      .maybeSingle();
  if (data == null) return null;
  return Product.fromJson(data);
});

// ─── Cart ─────────────────────────────────────────────────────────────────────

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  void add(Product product) {
    final idx = state.indexWhere((i) => i.product.id == product.id);
    if (idx >= 0) {
      final updated = [...state];
      updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity + 1);
      state = updated;
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
  }

  void remove(String productId) {
    state = state.where((i) => i.product.id != productId).toList();
  }

  void setQuantity(String productId, int qty) {
    if (qty <= 0) {
      remove(productId);
      return;
    }
    state = state.map((i) => i.product.id == productId ? i.copyWith(quantity: qty) : i).toList();
  }

  void clear() => state = [];

  double get total => state.fold(0, (sum, i) => sum + i.subtotal);
  int get itemCount => state.fold(0, (sum, i) => sum + i.quantity);
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider.notifier).total;
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider.notifier).itemCount;
});

// ─── Orders ───────────────────────────────────────────────────────────────────

final myOrdersProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final uid = Supabase.instance.client.auth.currentUser?.id;
  if (uid == null) return [];
  final data = await Supabase.instance.client
      .from('orders')
      .select('*, order_items(*)')
      .eq('user_id', uid)
      .order('created_at', ascending: false);
  return (data as List).map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
});

final orderDetailProvider = FutureProvider.autoDispose.family<Order?, String>((ref, id) async {
  final data = await Supabase.instance.client
      .from('orders')
      .select('*, order_items(*)')
      .eq('id', id)
      .maybeSingle();
  if (data == null) return null;
  return Order.fromJson(data);
});
