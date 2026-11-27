import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/group.dart';
import '../models/meeting.dart';
import 'supabase_service.dart';

/// Creates groups and meetings and loads the current user's groups.
class GroupService {
  /// Creates the service using the initialized Supabase client.
  GroupService({SupabaseClient? client})
    : _client = client ?? SupabaseService.client;

  final SupabaseClient _client;

  /// Returns groups visible to the current authenticated user.
  Future<List<Group>> getGroups() async {
    final rows = await _client
        .from('groups')
        .select()
        .order('created_at', ascending: false);
    return rows
        .map((row) => Group.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  /// Creates a group and adds the current user as its first member.
  Future<Group> createGroup(String name, String displayName) async {
    final response = await _client.rpc(
      'create_group',
      params: {'p_name': name, 'p_display_name': displayName},
    );
    return Group.fromJson(_responseMap(response));
  }

  /// Joins a group using its invitation token.
  Future<Group> joinGroup(String inviteToken, String displayName) async {
    final response = await _client.rpc(
      'join_group',
      params: {
        'p_invite_token': inviteToken,
        'p_display_name': displayName,
      },
    );
    return Group.fromJson(_responseMap(response));
  }

  /// Returns upcoming and past meetings visible to the current user.
  Future<List<Meeting>> getMeetings(String groupId) async {
    final rows = await _client
        .from('meetings')
        .select()
        .eq('group_id', groupId)
        .order('time');
    return rows
        .map((row) => Meeting.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  /// Finds one meeting in the specified group.
  Future<Meeting?> getMeeting(String groupId, String meetingId) async {
    final row = await _client
        .from('meetings')
        .select()
        .eq('group_id', groupId)
        .eq('id', meetingId)
        .maybeSingle();
    return row == null
        ? null
        : Meeting.fromJson(Map<String, dynamic>.from(row));
  }

  /// Creates a meeting after validating membership on the server.
  Future<Meeting> createMeeting({
    required String groupId,
    required String name,
    required String mode,
    required DateTime time,
  }) async {
    final response = await _client.rpc(
      'create_meeting',
      params: {
        'p_group_id': groupId,
        'p_name': name,
        'p_mode': mode,
        'p_time': time.toUtc().toIso8601String(),
      },
    );
    return Meeting.fromJson(_responseMap(response));
  }

  Map<String, dynamic> _responseMap(dynamic response) {
    if (response is! Map) {
      throw const FormatException('Supabase returned an invalid response.');
    }
    return Map<String, dynamic>.from(response);
  }
}
