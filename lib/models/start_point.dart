/// A participant's selected starting location.
class StartPoint {
  /// Creates a starting location with a display label and coordinates.
  const StartPoint({
    required this.label,
    required this.latitude,
    required this.longitude,
  });

  /// Human-readable name for the selected location.
  final String label;

  /// Latitude in decimal degrees.
  final double latitude;

  /// Longitude in decimal degrees.
  final double longitude;

  /// Creates a starting location from JSON.
  factory StartPoint.fromJson(Map<String, dynamic> json) => StartPoint(
    label: json['label'] as String,
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lon'] as num).toDouble(),
  );

  /// Converts this starting location to JSON.
  Map<String, dynamic> toJson() => {
    'label': label,
    'lat': latitude,
    'lon': longitude,
  };
}
