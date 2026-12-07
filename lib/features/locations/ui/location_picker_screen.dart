import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../theme/app_metrics.dart';
import '../../../widgets/dudes_app_bar.dart';
import '../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../domain/location_provider.dart';
import '../../../core/locale/l10n_extension.dart';

class LocationPickerScreen extends ConsumerWidget {
  const LocationPickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(locationsProvider);
    final selectedLocation = ref.watch(selectedLocationProvider);

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: context.l10n.locationPickerTitle,
        actions: [
          Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/images/dudes-logo-white.png'
                : 'assets/images/dudes-logo-black.png',
            height: 18,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          const SizedBox(width: AppSpace.space2),
        ],
      ),
      body: locationsAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (err, __) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: context.c.error),
              const SizedBox(height: AppSpace.space3),
              Text(
                context.l10n.locationPickerLoadError,
                style: AppText.bodyMd.copyWith(color: context.c.ink),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.space2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.space5),
                child: Text(
                  err.toString(),
                  style: AppText.caption.copyWith(color: context.c.error),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpace.space4),
              ElevatedButton(
                onPressed: () => ref.refresh(locationsProvider),
                child: Text(context.l10n.locationPickerRetryButton),
              ),
            ],
          ),
        ),
        data: (locations) => ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.space5,
            vertical: AppSpace.space4,
          ),
          children: [
            Text(
              context.l10n.locationPickerDescription,
              style: AppText.bodyMd.copyWith(color: context.c.inkMuted),
            ),
            const SizedBox(height: AppSpace.space4),
            ...locations.map((location) {
              final isSelected = selectedLocation?.id == location.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.space4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.radiusLg),
                  onTap: () {
                    ref.read(selectedLocationProvider.notifier).state = location;
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.c.bgBase,
                      borderRadius: BorderRadius.circular(AppRadius.radiusLg),
                      border: Border.all(
                        color: isSelected ? context.c.accent : context.c.line,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image placeholder 124px
                        Container(
                          height: 124,
                          width: double.infinity,
                          color: context.c.bgRaised,
                          child: Center(
                            child: Icon(
                              Icons.location_on_outlined,
                              size: 32,
                              color: context.c.inkFaint,
                            ),
                          ),
                        ),
                        // Info section
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpace.space4,
                            AppSpace.space3,
                            AppSpace.space4,
                            AppSpace.space4,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      location.name,
                                      style: AppText.bodyLg.copyWith(color: context.c.ink),
                                    ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpace.space2,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.c.accent,
                                        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.check, size: 12, color: context.c.onAccent),
                                          const SizedBox(width: 3),
                                          Text(
                                            context.l10n.locationPickerSelectedBadge,
                                            style: AppText.caption.copyWith(color: context.c.onAccent),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpace.space2),
                              Text(
                                location.address,
                                style: AppText.bodySm.copyWith(color: context.c.inkMuted),
                              ),
                              if (location.phone != null) ...[
                                const SizedBox(height: AppSpace.space3),
                                Row(
                                  children: [
                                    Text(
                                      '10:00–21:00',
                                      style: AppText.tabular.copyWith(color: context.c.inkMuted),
                                    ),
                                    const SizedBox(width: AppSpace.space3),
                                    Text(
                                      location.phone!,
                                      style: AppText.tabular.copyWith(color: context.c.inkMuted),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
