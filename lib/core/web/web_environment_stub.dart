/// What the browser says about itself. Off the web, everything is empty.
class WebEnvironment {
  const WebEnvironment({
    required this.userAgent,
    required this.maxTouchPoints,
    required this.isStandalone,
  });

  final String userAgent;
  final int maxTouchPoints;

  /// Whether the page runs as an installed (Home Screen) app.
  final bool isStandalone;
}

WebEnvironment readWebEnvironment() =>
    const WebEnvironment(userAgent: '', maxTouchPoints: 0, isStandalone: false);
