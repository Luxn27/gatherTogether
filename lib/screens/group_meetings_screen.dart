import 'package:material_ui/material_ui.dart';

import '../models/group.dart';
import '../models/meeting.dart';
import '../services/group_service.dart';
import '../strings.dart';
import '../widgets/invite_dialog.dart';
import 'create_meeting_dialog.dart';
import 'meeting_room_screen.dart';

/// Shows a group's meetings and group invitation.
class GroupMeetingsScreen extends StatefulWidget {
  /// Creates the group screen.
  const GroupMeetingsScreen({required this.group, super.key});

  /// Group shown on this screen.
  final Group group;

  @override
  State<GroupMeetingsScreen> createState() => _GroupMeetingsScreenState();
}

class _GroupMeetingsScreenState extends State<GroupMeetingsScreen> {
  final _groupService = GroupService();
  List<Meeting> _meetings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeetings();
  }

  Future<void> _loadMeetings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final meetings = await _groupService.getMeetings(widget.group.id);
      if (mounted) setState(() => _meetings = meetings);
    } on Exception {
      if (mounted) setState(() => _errorMessage = AppStrings.loadDataFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _createMeeting() async {
    final form = await CreateMeetingDialog.show(context);
    if (form == null) return;
    try {
      await _groupService.createMeeting(
        groupId: widget.group.id,
        name: form.name,
        mode: form.mode,
        time: form.time,
      );
      await _loadMeetings();
    } on Exception {
      if (mounted) _showMessage(AppStrings.backendActionFailed);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _groupInviteLink() => Uri(
    scheme: 'gathertogether',
    host: 'join',
    queryParameters: {'invite': widget.group.inviteToken},
  ).toString();

  Future<void> _openMeeting(Meeting meeting) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MeetingRoomScreen(
          group: widget.group,
          meeting: meeting,
        ),
      ),
    );
    if (mounted) _loadMeetings();
  }

  Widget _buildMeetings() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage case final message?) {
      return Center(child: Text(message));
    }
    if (_meetings.isEmpty) return const Center(child: Text(AppStrings.noMeetings));
    return RefreshIndicator(
      onRefresh: _loadMeetings,
      child: ListView.builder(
        itemCount: _meetings.length,
        itemBuilder: (context, index) => _buildMeetingTile(_meetings[index]),
      ),
    );
  }

  Widget _buildMeetingTile(Meeting meeting) {
    final formattedTime =
        '${MaterialLocalizations.of(context).formatFullDate(meeting.time)} '
        '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(meeting.time))}';
    final mode = meeting.mode == 'arrival'
        ? AppStrings.arrivalMode
        : AppStrings.departureMode;
    return ListTile(
      leading: const Icon(Icons.event_available),
      title: Text(meeting.name),
      subtitle: Text('$mode · $formattedTime'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openMeeting(meeting),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.group.name),
        actions: [
          IconButton(
            tooltip: AppStrings.inviteParticipants,
            onPressed: () => showInviteDialog(context, _groupInviteLink()),
            icon: const Icon(Icons.qr_code_2),
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            title: const Text(AppStrings.meetingsTitle),
            trailing: Text('${_meetings.length}'),
          ),
          Expanded(child: _buildMeetings()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createMeeting,
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.createMeeting),
      ),
    );
  }
}
