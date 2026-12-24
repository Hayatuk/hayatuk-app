class WebEnvironment {
  const WebEnvironment({
    required this.userAgent,
    required this.maxTouchPoints,
    required this.isStandalone,
  });

  final String userAgent;
  final int maxTouchPoints;

  final bool isStandalone;
}

WebEnvironment readWebEnvironment() =>
    const WebEnvironment(userAgent: '', maxTouchPoints: 0, isStandalone: false);
