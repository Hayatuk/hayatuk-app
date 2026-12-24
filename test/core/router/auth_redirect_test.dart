import 'package:flutter_test/flutter_test.dart';
import 'package:hayatuk/core/router/auth_redirect.dart';

void main() {
  String? redirect(String location, {bool init = true, bool auth = false}) =>
      authRedirect(
        isInitialized: init,
        isAuthenticated: auth,
        uri: Uri.parse(location),
      );

  group('cold start from a notification link keeps the request', () {
    test('before the session is restored, splash remembers the link', () {
      expect(
        redirect('/requests/r1/detail', init: false),
        '/splash?from=%2Frequests%2Fr1%2Fdetail',
      );
    });

    test('signed in: splash goes to the remembered link', () {
      expect(
        redirect('/splash?from=%2Frequests%2Fr1%2Fdetail', auth: true),
        '/requests/r1/detail',
      );
    });

    test('signed out: splash goes to login, still remembering it', () {
      expect(
        redirect('/splash?from=%2Frequests%2Fr1%2Fdetail'),
        '/login?from=%2Frequests%2Fr1%2Fdetail',
      );
    });

    test('after login, the remembered link opens', () {
      expect(
        redirect('/login?from=%2Frequests%2Fr1%2Fdetail', auth: true),
        '/requests/r1/detail',
      );
    });

    test('a signed-out visitor following a link is sent to login with it', () {
      expect(
        redirect('/requests/r1/detail'),
        '/login?from=%2Frequests%2Fr1%2Fdetail',
      );
    });
  });

  group('unchanged behaviour without a link', () {
    test('not initialized goes to splash', () {
      expect(redirect('/home', init: false), '/splash');
    });
    test('splash stays while initializing', () {
      expect(redirect('/splash', init: false), isNull);
    });
    test('splash → home when signed in', () {
      expect(redirect('/splash', auth: true), '/home');
    });
    test('splash → login when signed out', () {
      expect(redirect('/splash'), '/login');
    });
    test('signed out on a protected page → login', () {
      expect(redirect('/home'), '/login');
    });
    test('signed in on an auth page → home', () {
      expect(redirect('/login', auth: true), '/home');
    });
    test('signed out on an auth page stays', () {
      expect(redirect('/forgot-password'), isNull);
    });
    test('signed in on a protected page stays', () {
      expect(redirect('/requests/r1/detail', auth: true), isNull);
    });
  });

  group('the remembered link cannot point elsewhere', () {
    test('another site is ignored', () {
      expect(
        redirect('/splash?from=https%3A%2F%2Fevil.example', auth: true),
        '/home',
      );
    });
    test('a protocol-relative link is ignored', () {
      expect(redirect('/login?from=%2F%2Fevil.example', auth: true), '/home');
    });
  });
}
