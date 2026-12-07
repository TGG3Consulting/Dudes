import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../locations/domain/location_provider.dart';

class AdminLocationsScreen extends ConsumerWidget {
  const AdminLocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(adminLocationsProvider);

    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.space2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text(
        context.l10n.adminBadgeLabel,
        style: AppText.caption.copyWith(color: context.c.accent),
      ),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.locationsTitle,
              style: AppText.headingSm.copyWith(color: context.c.ink),
            ),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: locationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(adminLocationsProvider),
                  child: Text(context.l10n.locationPickerRetryButton),
                ),
              ),
              data: (locations) => ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space5,
                  vertical: AppSpace.space4,
                ),
                children: [
                  ...locations.map(
                    (loc) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.space3),
                      child: GestureDetector(
                        onTap: () => context.push('/admin/locations/${loc.id}'),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpace.space4),
                          decoration: BoxDecoration(
                            color: context.c.bgRaised,
                            borderRadius: BorderRadius.circular(
                              AppRadius.radiusMd,
                            ),
                            border: Border.all(
                              color: loc.altegioBranchId == null
                                  ? context.c.error
                                  : context.c.line,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            loc.name,
                                            style: AppText.bodySm.copyWith(
                                              color: context.c.ink,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpace.space2,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: loc.isActive
                                                ? context.c.successWash
                                                : context.c.bgBase,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.radiusPill,
                                            ),
                                            border: Border.all(
                                              color: loc.isActive
                                                  ? context.c.success
                                                  : context.c.line,
                                            ),
                                          ),
                                          child: Text(
                                            loc.isActive
                                                ? context
                                                    .l10n.locationActiveStatus
                                                : context.l10n
                                                    .locationInactiveStatus,
                                            style: AppText.caption.copyWith(
                                              color: loc.isActive
                                                  ? context.c.success
                                                  : context.c.inkMuted,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      loc.address,
                                      style: AppText.caption.copyWith(
                                        color: context.c.inkMuted,
                                      ),
                                    ),
                                    Text(
                                      loc.altegioBranchId != null
                                          ? 'Altegio ID ${loc.altegioBranchId}'
                                          : context.l10n.altegioIdNotSet,
                                      style: AppText.caption.copyWith(
                                        color: loc.altegioBranchId != null
                                            ? context.c.inkFaint
                                            : context.c.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpace.space2),
                              Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: context.c.inkMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final location in locations.where(
                    (l) => l.isActive && l.altegioBranchId == null,
                  ))
                    Container(
                      padding: const EdgeInsets.all(AppSpace.space4),
                      decoration: BoxDecoration(
                        color: context.c.errorWash,
                        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                        border: Border.all(color: context.c.error),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_outlined,
                            size: 20,
                            color: context.c.error,
                          ),
                          const SizedBox(width: AppSpace.space3),
                          Expanded(
                            child: Text(
                              context.l10n.locationMissingAltegioIdWarning(
                                location.name,
                              ),
                              style: AppText.caption.copyWith(
                                color: context.c.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpace.space5,
              AppSpace.space3,
              AppSpace.space5,
              AppSpace.space5 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: context.c.bgBase,
              border: Border(top: BorderSide(color: context.c.line)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/admin/locations/new'),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addSalonButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
