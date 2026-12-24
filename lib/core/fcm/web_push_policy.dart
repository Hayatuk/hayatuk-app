import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum WebPushAction { subscribe, prompt, disableDonor }

WebPushAction webPushActionFor(AuthorizationStatus status) => switch (status) {
  AuthorizationStatus.authorized ||
  AuthorizationStatus.provisional => WebPushAction.subscribe,
  AuthorizationStatus.notDetermined => WebPushAction.prompt,
  AuthorizationStatus.denied => WebPushAction.disableDonor,
};

class WebPushPrompt extends Notifier<bool> {
  @override
  bool build() => false;

  void show() => state = true;
  void hide() => state = false;
}

final webPushPromptProvider = NotifierProvider<WebPushPrompt, bool>(
  WebPushPrompt.new,
);
