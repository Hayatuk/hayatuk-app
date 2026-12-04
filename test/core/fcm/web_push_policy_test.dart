import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayatuk/core/fcm/web_push_policy.dart';

void main() {
  test('granted permission subscribes', () {
    expect(
      webPushActionFor(AuthorizationStatus.authorized),
      WebPushAction.subscribe,
    );
    expect(
      webPushActionFor(AuthorizationStatus.provisional),
      WebPushAction.subscribe,
    );
  });

  test('a new iPhone that was never asked gets the banner, '
      'and its donor status is left alone', () {
    expect(
      webPushActionFor(AuthorizationStatus.notDetermined),
      WebPushAction.prompt,
    );
  });

  test('refused permission turns donor status off, like native', () {
    expect(
      webPushActionFor(AuthorizationStatus.denied),
      WebPushAction.disableDonor,
    );
  });
}
