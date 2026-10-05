import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../domain/admin_models.dart';
import '../../domain/admin_provider.dart';
import '../../../../core/locale/l10n_extension.dart';

class ClientsListScreen extends ConsumerStatefulWidget {
  const ClientsListScreen({super.key});

  @override
  ConsumerState<ClientsListScreen> createState() => _ClientsListScreenState();
}

class _ClientsListScreenState extends ConsumerState<ClientsListScreen> {
  String _search = '';

  String _initials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _tierName(int visits) {
    if (visits >= 15) return 'VIP';
    if (visits >= 8) return 'Красавчик';
    if (visits >= 3) return 'Свой';
    return 'Новичок';
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(adminClientsProvider);

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.clientsTitle,
              style: AppText.headingSm.copyWith(color: context.c.ink),
            ),
            const SizedBox(width: AppSpace.space2),
            Container(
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
                'Admin',
                style: AppText.caption.copyWith(color: context.c.accent),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, size: 20, color: context.c.ink),
            onPressed: () {},
          ),
        ],
      ),
      body: clientsAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: context.c.error),
              const SizedBox(height: AppSpace.space3),
              Text(context.l10n.loadClientsError,
                  style: AppText.bodyMd.copyWith(color: context.c.inkMuted)),
              TextButton(
                onPressed: () => ref.invalidate(adminClientsProvider),
                child: Text('Повторить',
                    style: AppText.bodyMd.copyWith(color: context.c.accent)),
              ),
            ],
          ),
        ),
        data: (clients) {
          final filtered = _search.isEmpty
              ? clients
              : clients.where((c) {
                  return (c.fullName?.toLowerCase().contains(_search) ??
                          false) ||
                      (c.phone?.contains(_search) ?? false);
                }).toList();

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => ref.invalidate(adminClientsProvider),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.space5,
                      vertical: AppSpace.space4,
                    ),
                    children: [
                      // Search bar
                      Container(
                        decoration: BoxDecoration(
                          color: context.c.bgRaised,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusMd),
                          border: Border.all(color: context.c.line),
                        ),
                        child: TextField(
                          style:
                              AppText.bodyMd.copyWith(color: context.c.ink),
                          decoration: InputDecoration(
                            hintText: context.l10n.searchHintNamePhoneEmail,
                            hintStyle: AppText.bodyMd
                                .copyWith(color: context.c.inkMuted),
                            prefixIcon: Icon(Icons.search,
                                size: 20, color: context.c.inkMuted),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.space4,
                                vertical: AppSpace.space3),
                          ),
                          onChanged: (v) =>
                              setState(() => _search = v.toLowerCase()),
                        ),
                      ),
                      const SizedBox(height: AppSpace.space3),

                      // Count line
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: AppText.bodySm
                                    .copyWith(color: context.c.inkMuted),
                                children: [
                                  const TextSpan(text: 'Найдено '),
                                  TextSpan(
                                    text: '${filtered.length}',
                                    style: AppText.bodySm
                                        .copyWith(color: context.c.ink),
                                  ),
                                  TextSpan(
                                      text: ' из ${clients.length}'),
                                ],
                              ),
                            ),
                          ),
                          if (_search.isNotEmpty)
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _search = ''),
                              child: Text(
                                'Сбросить',
                                style: AppText.bodySm.copyWith(
                                  color: context.c.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.space3),

                      // Client list (flat .li rows)
                      if (filtered.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSpace.space8),
                            child: Text(
                              context.l10n.clientsNotFound,
                              style: AppText.bodyMd
                                  .copyWith(color: context.c.inkMuted),
                            ),
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            color: context.c.bgRaised,
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusMd),
                            border: Border.all(color: context.c.line),
                          ),
                          child: Column(
                            children: filtered.asMap().entries.map((e) {
                              final i = e.key;
                              final c = e.value;
                              return _ClientRow(
                                client: c,
                                initials: _initials(c.displayName),
                                tier: _tierName(c.visitCount),
                                isLast: i == filtered.length - 1,
                              );
                            }).toList(),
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
                  color: context.c.bgBase,
                  border: Border(top: BorderSide(color: context.c.line)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: Text('Рассылка этим ${filtered.length}'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ClientRow extends StatelessWidget {
  final AdminClient client;
  final String initials;
  final String tier;
  final bool isLast;

  const _ClientRow({
    required this.client,
    required this.initials,
    required this.tier,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/admin/clients/${client.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4,
          vertical: AppSpace.space3,
        ),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: context.c.line)),
        ),
        child: Row(
          children: [
            // Avatar ava--sm
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: context.c.accentWash,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  initials,
                  style: AppText.bodySm.copyWith(
                    color: context.c.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        client.displayName,
                        style: AppText.bodySm.copyWith(
                          color: context.c.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: AppSpace.space2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.space2, vertical: 1),
                        decoration: BoxDecoration(
                          color: context.c.accentWash,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusPill),
                          border: Border.all(color: context.c.accent),
                        ),
                        child: Text(
                          tier,
                          style: AppText.caption
                              .copyWith(color: context.c.accent),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    client.phone ?? '—',
                    style:
                        AppText.caption.copyWith(color: context.c.inkMuted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${client.bonusBalance.toInt()}',
                  style: AppText.amountMd.copyWith(color: context.c.accent),
                ),
                const SizedBox(height: 2),
                Icon(Icons.chevron_right, size: 16, color: context.c.inkMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
