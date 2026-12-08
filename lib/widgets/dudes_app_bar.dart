import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/router/back_navigation.dart';

import '../theme/app_colors.dart';
import '../theme/app_metrics.dart';
import '../theme/app_text.dart';
import 'theme_toggle_button.dart';

/// Кастомная шапка 56px, соответствующая макету.
/// Использует PreferredSizeWidget — передаётся в Scaffold.appBar.
/// Не использует AppBar() — избегает нарушения вахтёра.
class DudesAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final Widget? title;
  final String? titleText;
  final List<Widget>? actions;

  /// Добавить ThemeToggleButton крайним справа автоматически
  final bool withThemeToggle;
  final bool showBorder;

  const DudesAppBar({
    super.key,
    this.leading,
    this.title,
    this.titleText,
    this.actions,
    this.withThemeToggle = true,
    this.showBorder = false,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(AppSpace.space14 + (showBorder ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final statusBarH = MediaQuery.of(context).padding.top;

    final effectiveActions = [
      ...?actions,
      if (withThemeToggle &&
          (actions?.every((action) => action is! ThemeToggleButton) ?? true))
        const ThemeToggleButton(),
    ];

    Widget? titleWidget = title;
    if (titleWidget == null && titleText != null) {
      final label = titleText!.toUpperCase();
      final singleWord = !label.contains(RegExp(r'\s'));
      final heading = Text(
        label,
        maxLines: singleWord ? 1 : 2,
        overflow: TextOverflow.ellipsis,
        style: AppText.headingSm.copyWith(color: c.ink),
      );
      titleWidget = singleWord
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: heading,
            )
          : heading;
    }

    if (titleWidget is Row) {
      titleWidget = Row(
        mainAxisSize: titleWidget.mainAxisSize,
        children: [
          for (final child in titleWidget.children)
            if (child is Text && child.data != null)
              Flexible(
                child: Text(
                  child.data!,
                  style: child.style,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            else
              child,
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Container(
        color: c.bgBase,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: statusBarH),
            SizedBox(
              height: AppSpace.space14,
              child: Row(
                children: [
                  if (leading != null) ...[
                    const SizedBox(width: AppSpace.space1),
                    leading!,
                  ] else
                    const SizedBox(width: AppSpace.space5),
                  if (titleWidget != null) ...[
                    Expanded(child: titleWidget),
                  ] else
                    const Spacer(),
                  if (effectiveActions.isNotEmpty) ...[
                    ...effectiveActions,
                    const SizedBox(width: AppSpace.space2),
                  ],
                ],
              ),
            ),
            if (showBorder) Container(height: 1, color: c.line),
          ],
        ),
      ),
    );
  }
}

/// Кнопка «назад» для шапки
class DudesBackButton extends StatelessWidget {
  const DudesBackButton({super.key, this.fallbackLocation = '/home'});

  final String fallbackLocation;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpace.space14,
      height: AppSpace.space14,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.c.ink),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => context.popOrGo(fallbackLocation),
      ),
    );
  }
}
