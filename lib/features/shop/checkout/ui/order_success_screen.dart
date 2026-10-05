import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_text.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../../core/locale/l10n_extension.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String? orderId;
  const OrderSuccessScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgBase = context.c.bgBase;
    final line = context.c.line;

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        actions: [
          IconButton(
            icon: Icon(Icons.close, size: 20, color: context.c.ink),
            onPressed: () => context.go('/shop'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.space5,
                  AppSpace.space6,
                  AppSpace.space5,
                  AppSpace.space8,
                ),
                child: Column(
                  children: [
                    // Success icon
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: context.c.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(Icons.check, size: 28, color: context.c.onAccent),
                      ),
                    ),

                    const SizedBox(height: AppSpace.space5),

                    Text(
                      context.l10n.orderAccepted,
                      textAlign: TextAlign.center,
                      style: AppText.headingLg.copyWith(color: ink),
                    ),

                    const SizedBox(height: AppSpace.space3),

                    if (orderId != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(context.l10n.orderNumber, style: AppText.bodySm.copyWith(color: inkMuted)),
                          const SizedBox(width: AppSpace.space2),
                          Text(
                            '№ $orderId',
                            style: AppText.amountMd.copyWith(color: ink),
                          ),
                        ],
                      ),

                    const SizedBox(height: AppSpace.space6),

                    // Location card
                    Container(
                      padding: const EdgeInsets.all(AppSpace.space4),
                      decoration: BoxDecoration(
                        color: context.c.bgRaised,
                        border: Border.all(color: line),
                        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 20, color: inkMuted),
                          const SizedBox(width: AppSpace.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.pickupAddressFull,
                                  style: AppText.headingSm.copyWith(
                                      color: ink),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  context.l10n.orderCollectNotice,
                                  style: AppText.bodySm.copyWith(color: inkMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Dock
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpace.space5,
                AppSpace.space3,
                AppSpace.space5,
                AppSpace.space5 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: bgBase,
                border: Border(top: BorderSide(color: line)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/orders'),
                      child: Text(context.l10n.myOrders),
                    ),
                  ),
                  const SizedBox(height: AppSpace.space2),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => context.go('/shop'),
                      child: Text(
                        context.l10n.continueShopping,
                        style: AppText.bodySm.copyWith(color: inkMuted),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
