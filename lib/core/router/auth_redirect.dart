/// Pages a signed-out user may see.
const _authRoutes = {
  '/login',
  '/register',
  '/forgot-password',
  '/reset-password',
};

/// Where the router sends [uri] for the current session state, or null to
/// stay.
///
/// A page the user could not open yet (session still loading, or signed out)
/// is remembered in a `from` query parameter through /splash and /login, so
/// opening a notification link lands on that request once signed in.
String? authRedirect({
  required bool isInitialized,
  required bool isAuthenticated,
  required Uri uri,
}) {
  final path = uri.path;
  final from = _safeFrom(uri.queryParameters['from']);

  if (!isInitialized) {
    return path == '/splash' ? null : _withFrom('/splash', _remember(uri));
  }

  if (path == '/splash') {
    if (isAuthenticated) return from ?? '/home';
    return _withFrom('/login', from);
  }

  final isAuthRoute = _authRoutes.contains(path);
  if (!isAuthenticated && !isAuthRoute) {
    return _withFrom('/login', _remember(uri));
  }
  if (isAuthenticated && isAuthRoute) return from ?? '/home';
  return null;
}

/// The location worth coming back to, or null for the default landing pages.
String? _remember(Uri uri) {
  if (uri.path == '/home' || _authRoutes.contains(uri.path)) return null;
  return _safeFrom(uri.toString());
}

/// Only in-app paths: no other site, no protocol-relative `//host`.
String? _safeFrom(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  if (from == '/splash' || from.startsWith('/splash?')) return null;
  return from;
}

String _withFrom(String path, String? from) => from == null
    ? path
    : Uri(path: path, queryParameters: {'from': from}).toString();
