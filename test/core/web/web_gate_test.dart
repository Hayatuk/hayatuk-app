import 'package:flutter_test/flutter_test.dart';
import 'package:hayatuk/core/web/web_gate.dart';
import 'package:hayatuk/core/web/web_platform.dart';

void main() {
  final cases =
      <
        ({
          String name,
          bool isWeb,
          bool isRelease,
          WebPlatform platform,
          String path,
          String? want,
        })
      >[
        (
          name: 'native app is never gated',
          isWeb: false,
          isRelease: true,
          platform: WebPlatform.desktop,
          path: '/home',
          want: null,
        ),
        (
          name:
              'debug build (flutter run) is not gated, for desktop Chrome testing',
          isWeb: true,
          isRelease: false,
          platform: WebPlatform.desktop,
          path: '/home',
          want: null,
        ),
        (
          name: 'installed iPhone keeps a notification deep link',
          isWeb: true,
          isRelease: true,
          platform: WebPlatform.iosInstalled,
          path: '/requests/x/detail',
          want: null,
        ),
        (
          name: 'iPhone in Safari goes to the install guide',
          isWeb: true,
          isRelease: true,
          platform: WebPlatform.iosBrowser,
          path: '/home',
          want: '/install',
        ),
        (
          name: 'iPhone in Safari already on the guide stays',
          isWeb: true,
          isRelease: true,
          platform: WebPlatform.iosBrowser,
          path: '/install',
          want: null,
        ),
        (
          name: 'Android goes to the unsupported screen',
          isWeb: true,
          isRelease: true,
          platform: WebPlatform.android,
          path: '/login',
          want: '/unsupported',
        ),
        (
          name: 'installed iPhone never sees the install guide',
          isWeb: true,
          isRelease: true,
          platform: WebPlatform.iosInstalled,
          path: '/install',
          want: '/splash',
        ),
        (
          name: 'iPhone in Safari on the unsupported screen goes to the guide',
          isWeb: true,
          isRelease: true,
          platform: WebPlatform.iosBrowser,
          path: '/unsupported',
          want: '/install',
        ),
        (
          name: 'native app never sees the gate screens',
          isWeb: false,
          isRelease: true,
          platform: WebPlatform.desktop,
          path: '/unsupported',
          want: '/splash',
        ),
        (
          name: 'debug build never sees the gate screens',
          isWeb: true,
          isRelease: false,
          platform: WebPlatform.desktop,
          path: '/install',
          want: '/splash',
        ),
        (
          name: 'desktop already on the unsupported screen stays',
          isWeb: true,
          isRelease: true,
          platform: WebPlatform.desktop,
          path: '/unsupported',
          want: null,
        ),
      ];

  for (final c in cases) {
    test(c.name, () {
      expect(
        webGateRedirect(
          isWeb: c.isWeb,
          isRelease: c.isRelease,
          platform: c.platform,
          path: c.path,
        ),
        c.want,
      );
    });
  }
}
