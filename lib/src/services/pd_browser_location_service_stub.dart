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
    return null;
  }
}
