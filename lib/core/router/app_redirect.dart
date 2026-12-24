import 'package:hayatuk/core/router/auth_redirect.dart';
import 'package:hayatuk/core/web/web_gate.dart';
import 'package:hayatuk/core/web/web_platform.dart';

String? appRedirect({
  required bool isWeb,
  required bool isRelease,
  required WebPlatform platform,
  required bool isInitialized,
  required bool isAuthenticated,
  required Uri uri,
}) {
  final gate = webGateRedirect(
    isWeb: isWeb,
    isRelease: isRelease,
    platform: platform,
    path: uri.path,
  );
  if (gate != null) return gate;
  // On a gate screen, skip the session check: it would loop via /splash.
  final held = webGateScreen(
    isWeb: isWeb,
    isRelease: isRelease,
    platform: platform,
  );
  if (held != null) return null;

  return authRedirect(
    isInitialized: isInitialized,
    isAuthenticated: isAuthenticated,
    uri: uri,
  );
}
