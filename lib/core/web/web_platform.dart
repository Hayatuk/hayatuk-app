enum WebPlatform { iosInstalled, iosBrowser, android, desktop }

WebPlatform classifyWebPlatform({
  required String userAgent,
  required int maxTouchPoints,
  required bool isStandalone,
}) {
  final isIos =
      RegExp('iPhone|iPad|iPod').hasMatch(userAgent) ||
      // iPadOS Safari reports a Mac user agent.
      (userAgent.contains('Macintosh') && maxTouchPoints > 1);
  if (isIos) {
    return isStandalone ? WebPlatform.iosInstalled : WebPlatform.iosBrowser;
  }
  if (userAgent.contains('Android')) return WebPlatform.android;
  return WebPlatform.desktop;
}
