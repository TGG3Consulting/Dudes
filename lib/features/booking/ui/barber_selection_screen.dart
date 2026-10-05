import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;

class BarberSelectionScreen extends StatelessWidget {
  const BarberSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DudesAppBar(
        leading: DudesBackButton(),
        titleText: 'Выбор барбера',
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.construction, size: 48, color: context.c.accentInk),
            const SizedBox(height: 8),
            const Text('Under construction'),
          ],
        ),
      ),
    );
  }
}
