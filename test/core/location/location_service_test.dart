import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hayatuk/core/location/location_service.dart';

/// A Geolocator like the web one: permission granted, a fresh fix available,
/// but no last known position (geolocator_web throws for it).
class _WebLikeGeolocator extends GeolocatorPlatform {
  _WebLikeGeolocator(this.fix);

  final Position fix;
  int currentPositionCalls = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) =>
      throw UnsupportedError('getLastKnownPosition is not supported');

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    currentPositionCalls++;
    return fix;
  }
}

Position _position(double lat, double lng) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: DateTime.now(),
  accuracy: 10,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  late GeolocatorPlatform original;
  setUp(() => original = GeolocatorPlatform.instance);
  tearDown(() => GeolocatorPlatform.instance = original);

  test('without a last known position (web), a fresh fix is used', () async {
    final geo = _WebLikeGeolocator(_position(35.55, 6.17));
    GeolocatorPlatform.instance = geo;

    final position = await LocationService().getCurrentPosition();

    expect(position.latitude, 35.55);
    expect(position.longitude, 6.17);
    expect(geo.currentPositionCalls, 1);
  });
}
