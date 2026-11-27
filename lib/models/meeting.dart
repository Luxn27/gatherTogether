/// A scheduled meeting belonging to a group.
class Meeting {
  /// Creates a meeting with its time and travel mode.
  const Meeting({
    required this.id,
    required this.groupId,
    required this.name,
    required this.mode,
    required this.time,
  });

  /// Database identifier.
  final String id;

  /// Identifier of the owning group.
  final String groupId;

  /// Name displayed to participants.
  final String name;

  /// Whether participants travel for a departure or arrival time.
  final String mode;

  /// Scheduled meeting time.
  final DateTime time;

  /// Creates a meeting from a Supabase JSON row.
  factory Meeting.fromJson(Map<String, dynamic> json) => Meeting(
    id: json['id'] as String,
    groupId: json['group_id'] as String,
    name: json['name'] as String,
    mode: json['mode'] as String,
    time: DateTime.parse(json['time'] as String).toLocal(),
  );

  /// Converts this meeting to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'group_id': groupId,
    'name': name,
    'mode': mode,
    'time': time.toUtc().toIso8601String(),
  };
}
