import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/group.dart';
import '../models/meeting.dart';
import '../models/participant.dart';
import '../models/start_point.dart';
import '../services/meeting_service.dart';
import '../strings.dart';
import '../widgets/invite_dialog.dart';
import 'start_point_screen.dart';

/// Shows realtime participants and lets a user share a meeting start point.
class MeetingRoomScreen extends StatefulWidget {
  /// Creates a room for the selected group meeting.
  const MeetingRoomScreen({
    required this.group,
    required this.meeting,
    super.key,
  });

  /// Group that owns the meeting.
  final Group group;

  /// Meeting displayed in this room.
  final Meeting meeting;

  @override
  State<MeetingRoomScreen> createState() => _MeetingRoomScreenState();
}

class _MeetingRoomScreenState extends State<MeetingRoomScreen> {
  final _meetingService = MeetingService();
  List<Participant> _participants = [];
  RealtimeChannel? _participantChannel;
  bool _isLoading = true;
  bool _isJoining = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _participantChannel = _meetingService.watchParticipants(
      widget.meeting.id,
      _refreshParticipants,
    );
    _loadParticipants();
  }

  @override
  void dispose() {
    final channel = _participantChannel;
    if (channel != null) unawaited(_meetingService.stopWatching(channel));
    super.dispose();
  }

  Future<void> _refreshParticipants() async {
    if (mounted) await _loadParticipants();
  }

  Future<void> _loadParticipants() async {
    try {
      final participants = await _meetingService.getParticipants(
        widget.meeting.id,
      );
      if (mounted) {
        setState(() {
          _participants = participants;
          _errorMessage = null;
        });
      }
    } on Exception {
      if (mounted) setState(() => _errorMessage = AppStrings.loadDataFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _joinMeeting() async {
    final displayName = await _requestDisplayName();
    if (displayName == null || !mounted) return;

    final startPoint = await Navigator.of(context).push<StartPoint>(
      MaterialPageRoute<StartPoint>(
        builder: (_) => const StartPointScreen(supabaseConfigured: true),
      ),
    );
    if (startPoint == null || !mounted) return;

    setState(() => _isJoining = true);
    try {
      await _meetingService.joinMeeting(
        inviteToken: widget.group.inviteToken,
        meetingId: widget.meeting.id,
        displayName: displayName,
        startPoint: startPoint,
      );
      await _loadParticipants();
    } on Exception {
      if (mounted) _showMessage(AppStrings.backendActionFailed);
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Future<String?> _requestDisplayName() async {
    final controller = TextEditingController();
    final displayName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.displayName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: AppStrings.displayName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text(AppStrings.continueLabel),
          ),
        ],
      ),
    );
    controller.dispose();
    if (displayName == null) return null;
    if (displayName.isEmpty && mounted) {
      _showMessage(AppStrings.requiredFields);
      return null;
    }
    return displayName;
  }

  String _meetingInviteLink() => Uri(
    scheme: 'gathertogether',
    host: 'join',
    queryParameters: {
      'invite': widget.group.inviteToken,
      'meeting': widget.meeting.id,
    },
  ).toString();

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _meetingDetails(BuildContext context) {
    final mode = widget.meeting.mode == 'arrival'
        ? AppStrings.arrivalMode
        : AppStrings.departureMode;
    final date = MaterialLocalizations.of(context).formatFullDate(
      widget.meeting.time,
    );
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(widget.meeting.time),
    );
    return '$mode · $date · $time';
  }

  Widget _buildParticipants() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage case final message?) {
      return Center(child: Text(message));
    }
    if (_participants.isEmpty) {
      return const Center(child: Text(AppStrings.noParticipants));
    }
    return RefreshIndicator(
      onRefresh: _loadParticipants,
      child: ListView.builder(
        itemCount: _participants.length,
        itemBuilder: (context, index) => _buildParticipantTile(
          _participants[index],
        ),
      ),
    );
  }

  Widget _buildParticipantTile(Participant participant) {
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person_outline)),
      title: Text(participant.name),
      subtitle: Text(
        '${participant.latitude.toStringAsFixed(5)}, '
        '${participant.longitude.toStringAsFixed(5)}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meeting.name),
        actions: [
          IconButton(
            tooltip: AppStrings.inviteParticipants,
            onPressed: () => showInviteDialog(context, _meetingInviteLink()),
            icon: const Icon(Icons.qr_code_2),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(widget.group.name),
            subtitle: Text(_meetingDetails(context)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isJoining ? null : _joinMeeting,
                icon: _isJoining
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.location_on_outlined),
                label: const Text(AppStrings.joinThisMeeting),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              '${AppStrings.participantsTitle} (${_participants.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(child: _buildParticipants()),
        ],
      ),
    );
  }
}
