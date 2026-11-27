import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/participant.dart';
import '../models/start_point.dart';
import 'supabase_service.dart';

/// Joins meetings and watches participants in realtime.
class MeetingService {
  /// Creates the service using the initialized Supabase client.
  MeetingService({SupabaseClient? client})
    : _client = client ?? SupabaseService.client;

  final SupabaseClient _client;

  /// Stores the participant's current start point through a secure RPC.
  Future<void> joinMeeting({
    required String inviteToken,
    required String meetingId,
    required String displayName,
    required StartPoint startPoint,
  }) async {
    await _client.rpc(
      'join_meeting',
      params: {
        'p_invite_token': inviteToken,
        'p_meeting_id': meetingId,
        'p_display_name': displayName,
        'p_lat': startPoint.latitude,
        'p_lon': startPoint.longitude,
      },
    );
  }

  /// Loads non-expired participant locations for a meeting.
  Future<List<Participant>> getParticipants(String meetingId) async {
    final rows = await _client
        .from('participants')
        .select()
        .eq('meeting_id', meetingId)
        .gt('expires_at', DateTime.now().toUtc().toIso8601String())
        .order('name');
    return rows
        .map((row) => Participant.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  /// Subscribes to changes for a single meeting's participants.
  RealtimeChannel watchParticipants(
    String meetingId,
    void Function() onChange,
  ) {
    return _client
        .channel('meeting-participants-$meetingId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'participants',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'meeting_id',
            value: meetingId,
          ),
          callback: (_) => onChange(),
        )
        .subscribe();
  }

  /// Removes a realtime channel when its meeting screen closes.
  Future<void> stopWatching(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
