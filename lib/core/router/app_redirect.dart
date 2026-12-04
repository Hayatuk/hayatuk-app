import 'package:hayatuk/core/router/auth_redirect.dart';
import 'package:hayatuk/core/web/web_gate.dart';
import 'package:hayatuk/core/web/web_platform.dart';

/// The router's redirect: the web gate first, then the session check.
///
/// A gated browser stays on its gate screen: the session check must not run
/// there, or it sends the visitor to /splash and the gate sends them back.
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
