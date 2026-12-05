import 'package:geolocator/geolocator.dart';

class LocationFix {
  final double lat;
  final double lng;
  final DateTime at;
  LocationFix(this.lat, this.lng, this.at);
}

/// One-time location lookup. Returns null when permission is denied, services
/// are off or the lookup times out; the SOS flow must keep working either way.
Future<LocationFix?> getLocationFix() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return null;
    }
    final p = await Geolocator.getCurrentPosition(
      timeLimit: const Duration(seconds: 8),
    );
    return LocationFix(p.latitude, p.longitude, DateTime.now());
  } catch (_) {
    return null;
  }
}
