import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../../core/locale/l10n_extension.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: context.l10n.bookingConfirmationTitle,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.construction, size: 48, color: context.c.accentInk),
            const SizedBox(height: 8),
            Text(context.l10n.underConstruction),
          ],
        ),
      ),
    );
  }
}
