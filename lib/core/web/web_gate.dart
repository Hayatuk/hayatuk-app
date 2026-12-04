import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hayatuk/core/web/web_environment.dart';
import 'package:hayatuk/core/web/web_platform.dart';

/// The visitor's browser, read once. Off the web this is [WebPlatform.desktop],
/// which [webGateRedirect] ignores because `isWeb` is false there.
final webPlatformProvider = Provider<WebPlatform>((ref) {
  final env = readWebEnvironment();
  return classifyWebPlatform(
    userAgent: env.userAgent,
    maxTouchPoints: env.maxTouchPoints,
    isStandalone: env.isStandalone,
  );
});

/// Where a visitor must be sent before seeing [path], or null to let them
/// through.
///
/// Only release web builds (stg and prod) are gated, so `flutter run` (debug)
/// stays testable in a desktop browser. Only an iPhone/iPad running the installed app gets the app. The
/// gate screens themselves are only reachable when the gate sends there:
/// anyone else on them (native, dev, installed iPhone) goes to /splash.
String? webGateRedirect({
  required bool isWeb,
  required bool isRelease,
  required WebPlatform platform,
  required String path,
}) {
  final target = webGateScreen(
    isWeb: isWeb,
    isRelease: isRelease,
    platform: platform,
  );
  if (target != null) return target == path ? null : target;
  return _gateScreens.contains(path) ? '/splash' : null;
}

/// The screen a gated browser is held on (install guide or unsupported), or
/// null when this visitor gets the app.
String? webGateScreen({
  required bool isWeb,
  required bool isRelease,
  required WebPlatform platform,
}) {
  if (!isWeb || !isRelease) return null;
  return switch (platform) {
    WebPlatform.iosInstalled => null,
    WebPlatform.iosBrowser => '/install',
    WebPlatform.android || WebPlatform.desktop => '/unsupported',
  };
}

const _gateScreens = {'/install', '/unsupported'};
