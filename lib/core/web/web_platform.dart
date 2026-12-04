/// What kind of browser is running the web build.
///
/// The web build is meant for iPhone and iPad only: Android users have the
/// native app on Google Play, and a desktop has no GPS for the location grid.
enum WebPlatform {
  /// iPhone/iPad, opened from the Home Screen: the only place iOS web push works.
  iosInstalled,

  /// iPhone/iPad in a browser tab: must be added to the Home Screen first.
  iosBrowser,

  android,
  desktop,
}

/// Classifies the browser from what `navigator` reports.
///
/// iPadOS Safari asks for desktop sites and reports a Mac user agent, so a
/// "Macintosh" with a touch screen is treated as iOS.
WebPlatform classifyWebPlatform({
  required String userAgent,
  required int maxTouchPoints,
  required bool isStandalone,
}) {
  final isIos =
      RegExp('iPhone|iPad|iPod').hasMatch(userAgent) ||
      (userAgent.contains('Macintosh') && maxTouchPoints > 1);
  if (isIos) {
    return isStandalone ? WebPlatform.iosInstalled : WebPlatform.iosBrowser;
  }
  if (userAgent.contains('Android')) return WebPlatform.android;
  return WebPlatform.desktop;
}
