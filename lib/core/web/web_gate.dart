import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hayatuk/core/web/web_environment.dart';
import 'package:hayatuk/core/web/web_platform.dart';

final webPlatformProvider = Provider<WebPlatform>((ref) {
  final env = readWebEnvironment();
  return classifyWebPlatform(
    userAgent: env.userAgent,
    maxTouchPoints: env.maxTouchPoints,
    isStandalone: env.isStandalone,
  );
});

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
