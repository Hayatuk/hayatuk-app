import 'package:flutter_test/flutter_test.dart';
import 'package:hayatuk/core/router/app_redirect.dart';
import 'package:hayatuk/core/web/web_platform.dart';

void main() {
  String? redirect(
    String location, {
    WebPlatform platform = WebPlatform.iosInstalled,
    bool isWeb = true,
    bool isRelease = true,
    bool init = false,
    bool auth = false,
  }) => appRedirect(
    isWeb: isWeb,
    isRelease: isRelease,
    platform: platform,
    isInitialized: init,
    isAuthenticated: auth,
    uri: Uri.parse(location),
  );

  /// Follows redirects the way go_router does, failing on a loop.
  String settle(String location, WebPlatform platform, {bool init = false}) {
    final seen = <String>{location};
    var current = location;
    while (true) {
      final next = redirect(current, platform: platform, init: init);
      if (next == null) return current;
      if (!seen.add(next)) fail('redirect loop: ${[...seen, next]}');
      current = next;
    }
  }

  group(
    'a gated browser settles on its gate screen, session loading or not',
    () {
      for (final init in [false, true]) {
        test('desktop -> /unsupported (init: $init)', () {
          expect(settle('/', WebPlatform.desktop, init: init), '/unsupported');
        });
        test('Android -> /unsupported (init: $init)', () {
          expect(
            settle('/splash', WebPlatform.android, init: init),
            '/unsupported',
          );
        });
        test('iPhone Safari -> /install (init: $init)', () {
          expect(
            settle('/login', WebPlatform.iosBrowser, init: init),
            '/install',
          );
        });
      }
    },
  );

  test('installed iPhone still goes through the session check', () {
    expect(redirect('/home'), '/splash');
    expect(redirect('/install', init: true), '/splash');
  });

  test('native app is never gated', () {
    expect(redirect('/home', isWeb: false, init: true, auth: true), isNull);
  });
}
