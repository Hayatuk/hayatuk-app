import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'web_environment_stub.dart';

export 'web_environment_stub.dart' show WebEnvironment;

WebEnvironment readWebEnvironment() {
  final navigator = web.window.navigator;
  // Safari exposes the non-standard `navigator.standalone` for Home Screen
  // apps; other browsers use the display-mode media query.
  final legacyStandalone =
      (navigator as JSObject)
          .getProperty<JSAny?>('standalone'.toJS)
          ?.dartify() ==
      true;
  return WebEnvironment(
    userAgent: navigator.userAgent,
    maxTouchPoints: navigator.maxTouchPoints,
    isStandalone:
        legacyStandalone ||
        web.window.matchMedia('(display-mode: standalone)').matches,
  );
}
