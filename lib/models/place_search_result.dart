/// A location returned by the Nominatim address search.
class PlaceSearchResult {
  /// Creates a search result with a display label and WGS84 coordinates.
  const PlaceSearchResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
  });

  /// Human-readable address or place name.
  final String displayName;

  /// Latitude in decimal degrees.
  final double latitude;

  /// Longitude in decimal degrees.
  final double longitude;

  /// Creates a result from a Nominatim JSON object.
  factory PlaceSearchResult.fromJson(Map<String, dynamic> json) {
    final latitude = double.tryParse(json['lat']?.toString() ?? '');
    final longitude = double.tryParse(json['lon']?.toString() ?? '');
    final displayName = json['display_name'];

    if (latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        !latitude.isFinite ||
        longitude < -180 ||
        longitude > 180 ||
        !longitude.isFinite ||
        displayName is! String ||
        displayName.trim().isEmpty) {
      throw const FormatException('Invalid place search result.');
    }

    return PlaceSearchResult(
      displayName: displayName,
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Converts this result to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
    'display_name': displayName,
    'lat': latitude,
    'lon': longitude,
  };
}
