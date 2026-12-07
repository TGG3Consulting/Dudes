import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

extension BackNavigation on BuildContext {
  void popOrGo(String fallbackLocation) {
    if (!mounted || ModalRoute.of(this)?.isCurrent == false) return;
    final navigator = Navigator.of(this);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      go(fallbackLocation);
    }
  }
}
