/// A group that owns shared meetings.
class Group {
  /// Creates a group with its invitation token and creation time.
  const Group({
    required this.id,
    required this.name,
    required this.inviteToken,
    required this.createdAt,
  });

  /// Database identifier.
  final String id;

  /// Name displayed to group members.
  final String name;

  /// Secret token used to join this group.
  final String inviteToken;

  /// Time the group was created.
  final DateTime createdAt;

  /// Creates a group from a Supabase JSON row.
  factory Group.fromJson(Map<String, dynamic> json) => Group(
    id: json['id'] as String,
    name: json['name'] as String,
    inviteToken: json['invite_token'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  /// Converts this group to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'invite_token': inviteToken,
    'created_at': createdAt.toIso8601String(),
  };
}
