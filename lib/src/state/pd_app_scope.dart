import 'package:flutter/material.dart';

import 'pd_app_state.dart';

class PDAppScope extends InheritedNotifier<PDAppState> {
  const PDAppScope({
    super.key,
    required PDAppState appState,
    required super.child,
  }) : super(notifier: appState);

  static PDAppState watch(BuildContext context) {
    final PDAppScope? scope =
    context.dependOnInheritedWidgetOfExactType<PDAppScope>();

    assert(scope != null, 'PDAppScope was not found in the widget tree.');

    return scope!.notifier!;
  }

  static PDAppState read(BuildContext context) {
    final InheritedElement? element =
    context.getElementForInheritedWidgetOfExactType<PDAppScope>();

    final PDAppScope? scope = element?.widget as PDAppScope?;

    assert(scope != null, 'PDAppScope was not found in the widget tree.');

    return scope!.notifier!;
  }
}