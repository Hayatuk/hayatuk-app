import 'package:flutter_test/flutter_test.dart';
import 'package:hayatuk/core/web/web_platform.dart';

const _iphoneSafari =
    'Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) '
    'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 '
    'Safari/604.1';
const _iphoneChrome =
    'Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) '
    'AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/126.0.6478.54 '
    'Mobile/15E148 Safari/604.1';
// iPadOS Safari asks for the desktop site by default and reports a Mac.
const _macSafari =
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 '
    '(KHTML, like Gecko) Version/17.5 Safari/605.1.15';
const _androidChrome =
    'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 '
    '(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36';
const _windowsChrome =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
    '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36';

void main() {
  WebPlatform classify(String ua, {int touch = 0, bool standalone = false}) =>
      classifyWebPlatform(
        userAgent: ua,
        maxTouchPoints: touch,
        isStandalone: standalone,
      );

  test('iPhone in Safari is iosBrowser', () {
    expect(classify(_iphoneSafari, touch: 5), WebPlatform.iosBrowser);
  });

  test('iPhone home-screen app is iosInstalled', () {
    expect(
      classify(_iphoneSafari, touch: 5, standalone: true),
      WebPlatform.iosInstalled,
    );
  });

  test('iPad reporting a Mac UA but with touch is iosBrowser', () {
    expect(classify(_macSafari, touch: 5), WebPlatform.iosBrowser);
  });

  test('a real Mac (no touch) is desktop', () {
    expect(classify(_macSafari), WebPlatform.desktop);
  });

  test('Android Chrome is android', () {
    expect(classify(_androidChrome, touch: 5), WebPlatform.android);
  });

  test('Windows Chrome is desktop', () {
    expect(classify(_windowsChrome), WebPlatform.desktop);
  });

  test(
    'Chrome on iPhone is iosBrowser (it cannot install, guide says Safari)',
    () {
      expect(classify(_iphoneChrome, touch: 5), WebPlatform.iosBrowser);
    },
  );
}
