import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_text.dart';
import '../../../../theme/app_metrics.dart';
import '../../domain/shop_provider.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../../core/locale/l10n_extension.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadPhone();
  }

  Future<void> _loadPhone() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    final data = await Supabase.instance.client
        .from('profiles')
        .select('phone')
        .eq('id', userId)
        .maybeSingle();
    if (mounted && data != null && data['phone'] != null) {
      _phoneCtrl.text = data['phone'] as String;
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final cartItems = ref.read(cartProvider);
      final total = ref.read(cartTotalProvider);
      final userId = Supabase.instance.client.auth.currentUser?.id;

      // Atomic: check stock + create order + decrement stock in one DB transaction
      String orderId;
      try {
        orderId = await Supabase.instance.client.rpc('create_shop_order', params: {
          'p_user_id': userId,
          'p_phone': _phoneCtrl.text.trim(),
          'p_note': _noteCtrl.text.trim(),
          'p_total': total,
          'p_items': cartItems.map((i) => {
            'product_id': i.product.id,
            'product_name': i.product.name,
            'price': i.product.price,
            'quantity': i.quantity,
          }).toList(),
        }) as String;
      } on PostgrestException catch (e) {
        setState(() => _loading = false);
        if (mounted) {
          final msg = e.message.contains('Недостаточно')
              ? e.message
              : context.l10n.orderErrorMessage;
          _showError(msg);
        }
        return;
      }

      // Fire-and-forget Altegio CRM sync (non-blocking)
      _syncToAltegio(orderId);

      ref.read(cartProvider.notifier).clear();
      ref.invalidate(myOrdersProvider);

      if (mounted) context.go('/order/success');
    } catch (e) {
      if (mounted) _showError(context.l10n.orderErrorMessage);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _syncToAltegio(String orderId) {
    Supabase.instance.client.functions.invoke(
      'altegio-sale',
      body: {'order_id': orderId},
    ).catchError((_) {}); // fire-and-forget, never block the user
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.orderErrorTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.okButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    if (items.isEmpty) {
      return Scaffold(
        appBar: DudesAppBar(
          leading: IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
            onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
          ),
          titleText: context.l10n.checkoutTitle,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 64, color: context.c.inkMuted),
              const SizedBox(height: AppSpace.space4),
              Text(context.l10n.emptyCartMessage, style: AppText.bodyMd),
              const SizedBox(height: AppSpace.space4),
              ElevatedButton(
                onPressed: () => context.go('/shop'),
                child: Text(context.l10n.backToShopButton),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: DudesAppBar(
        leading: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        titleText: context.l10n.checkoutTitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.space4),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.yourOrder, style: AppText.bodyLg),
                    const SizedBox(height: AppSpace.space3),
                    ...items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.space2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.product.name} × ${item.quantity}',
                                  style: AppText.bodyMd,
                                ),
                              ),
                              Text(
                                '${item.subtotal.toInt()} AMD',
                                style: AppText.bodySm
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        )),
                    Container(height: 1, color: context.c.line),
                    const SizedBox(height: AppSpace.space2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.checkoutTotal, style: AppText.label),
                        Text('${total.toInt()} AMD',
                            style:
                                AppText.label.copyWith(color: context.c.accent)),
                      ],
                    ),
                    const SizedBox(height: AppSpace.space6),
                    Text(context.l10n.contactDetails, style: AppText.bodyLg),
                    const SizedBox(height: AppSpace.space3),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: context.l10n.phoneLabel,
                        hintText: context.l10n.phoneHint,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return context.l10n.phoneValidationError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpace.space3),
                    TextFormField(
                      controller: _noteCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: context.l10n.commentLabel,
                        hintText: context.l10n.commentHint,
                        prefixIcon: const Icon(Icons.notes_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpace.space4),
            decoration: BoxDecoration(
              color: context.c.bgBase,
              boxShadow: [
                BoxShadow(
                    color: context.c.line.withAlpha(15),
                    blurRadius: 8,
                    offset: const Offset(0, -2))
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.confirmOrder),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
