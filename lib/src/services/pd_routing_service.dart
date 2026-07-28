import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class PDRoutingService {
  static const String _osrmBaseUrl =
      'https://router.project-osrm.org/route/v1/driving';

  static Future<List<LatLng>> getRoute({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) async {
    try {
      final Uri uri = Uri.parse(
        '$_osrmBaseUrl/$fromLng,$fromLat;$toLng,$toLat'
        '?geometries=geojson&overview=full',
      );

      final http.Response response = await http.get(uri);
      final Map<String, dynamic> data = json.decode(response.body) as Map<String, dynamic>;

      if (data['code'] != 'Ok') return [];

      final List<dynamic> coords =
          data['routes']?[0]?['geometry']?['coordinates'] as List<dynamic>? ?? [];

      return coords.map((c) {
        final List<dynamic> pair = c as List<dynamic>;
        return LatLng(
          (pair[1] as num).toDouble(),
          (pair[0] as num).toDouble(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
