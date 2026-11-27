/// A member's current starting point in a meeting.
class Participant {
  /// Creates a participant entry with the latest location.
  const Participant({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
  });

  /// Database identifier.
  final String id;

  /// Display name chosen by the participant.
  final String name;

  /// Latitude in decimal degrees.
  final double latitude;

  /// Longitude in decimal degrees.
  final double longitude;

  /// Time when the participant last shared a starting point.
  final DateTime updatedAt;

  /// Creates a participant from a Supabase JSON row.
  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
    id: json['id'] as String,
    name: json['name'] as String,
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lon'] as num).toDouble(),
    updatedAt: DateTime.parse(json['created_at'] as String).toLocal(),
  );

  /// Converts this participant to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lat': latitude,
    'lon': longitude,
    'created_at': updatedAt.toUtc().toIso8601String(),
  };
}
