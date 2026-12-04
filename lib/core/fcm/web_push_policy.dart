import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the web app does with push at login, given the browser's permission.
enum WebPushAction {
  /// Permission granted: get the token and send it to the server.
  subscribe,

  /// Never asked. Safari only shows the prompt from a tap, so show the
  /// "Enable notifications" banner and leave donor status as it is.
  prompt,

  /// Refused: same as native, a donor who can't be notified is switched off.
  disableDonor,
}

WebPushAction webPushActionFor(AuthorizationStatus status) => switch (status) {
  AuthorizationStatus.authorized ||
  AuthorizationStatus.provisional => WebPushAction.subscribe,
  AuthorizationStatus.notDetermined => WebPushAction.prompt,
  AuthorizationStatus.denied => WebPushAction.disableDonor,
};

/// Whether the web app shows the "Enable notifications" banner.
class WebPushPrompt extends Notifier<bool> {
  @override
  bool build() => false;

  void show() => state = true;
  void hide() => state = false;
}

final webPushPromptProvider = NotifierProvider<WebPushPrompt, bool>(
  WebPushPrompt.new,
);
