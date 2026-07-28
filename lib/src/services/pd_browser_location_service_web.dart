import 'dart:html' as html;

class PDLocationResult {
  const PDLocationResult({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class PDBrowserLocationService {
  PDBrowserLocationService._();

  static Future<PDLocationResult?> getCurrentLocation() async {
    try {
      final html.Geoposition position =
          await html.window.navigator.geolocation.getCurrentPosition(
        enableHighAccuracy: true,
      );

      final double? latitude = position.coords?.latitude?.toDouble();
      final double? longitude = position.coords?.longitude?.toDouble();

      if (latitude == null || longitude == null) {
        return null;
      }

      return PDLocationResult(
        latitude: latitude,
        longitude: longitude,
      );
    } catch (_) {
      return null;
    }
  }
}
