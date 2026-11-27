import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/group.dart';
import '../models/meeting.dart';
import '../services/group_service.dart';
import '../strings.dart';
import 'group_meetings_screen.dart';
import 'meeting_room_screen.dart';

/// Displays groups and invitation actions.
class HomeScreen extends StatefulWidget {
  /// Creates the home screen with the startup connection status.
  const HomeScreen({
    required this.supabaseConfigured,
    this.initializationError,
    super.key,
  });

  /// Whether Supabase configuration values were provided.
  final bool supabaseConfigured;

  /// English startup error when Supabase could not initialize.
  final String? initializationError;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GroupService? _groupService;
  StreamSubscription<Uri>? _linkSubscription;
  List<Group> _groups = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.supabaseConfigured && widget.initializationError == null) {
      _groupService = GroupService();
      unawaited(_loadGroups());
      if (!kIsWeb) unawaited(_listenForInvitations());
    }
  }

  @override
  void dispose() {
    unawaited(_linkSubscription?.cancel());
    super.dispose();
  }

  Future<void> _listenForInvitations() async {
    try {
      final appLinks = AppLinks();
      _linkSubscription = appLinks.uriLinkStream.listen(
        _handleInvitation,
        onError: (Object _) {
          if (mounted) _showMessage(AppStrings.invalidInvitation);
        },
      );
      final initialLink = await appLinks.getInitialLink();
      if (initialLink != null && mounted) {
        await _joinGroup(initialInvitation: initialLink.toString());
      }
    } on Exception {
      if (mounted) _showMessage(AppStrings.invalidInvitation);
    }
  }

  void _handleInvitation(Uri uri) {
    if (uri.scheme != 'gathertogether' ||
        uri.host != 'join' ||
        !uri.queryParameters.containsKey('invite')) {
      return;
    }
    unawaited(_joinGroup(initialInvitation: uri.toString()));
  }

  Future<void> _loadGroups() async {
    final service = _groupService;
    if (service == null) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final groups = await service.getGroups();
      if (mounted) setState(() => _groups = groups);
    } on Exception {
      if (mounted) setState(() => _errorMessage = AppStrings.loadDataFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<List<String>?> _showGroupForm({
    required bool joining,
    String initialInvitation = '',
  }) async {
    final firstController = TextEditingController(text: initialInvitation);
    final nameController = TextEditingController();
    final values = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(joining ? AppStrings.joinGroup : AppStrings.createGroup),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: firstController,
              decoration: InputDecoration(
                labelText: joining
                    ? AppStrings.invitationLinkOrCode
                    : AppStrings.groupName,
              ),
            ),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: AppStrings.displayName,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, [
              firstController.text.trim(),
              nameController.text.trim(),
            ]),
            child: Text(joining ? AppStrings.joinGroup : AppStrings.createGroup),
          ),
        ],
      ),
    );
    firstController.dispose();
    nameController.dispose();
    return values;
  }

  Future<void> _createGroup() async {
    final service = _groupService;
    if (service == null) return;
    final values = await _showGroupForm(joining: false);
    if (values == null) return;
    if (values.any((value) => value.isEmpty)) {
      _showMessage(AppStrings.requiredFields);
      return;
    }
    try {
      final group = await service.createGroup(values[0], values[1]);
      await _loadGroups();
      if (mounted) _openGroup(group);
    } on Exception {
      if (mounted) _showMessage(AppStrings.backendActionFailed);
    }
  }

  Future<void> _joinGroup({String initialInvitation = ''}) async {
    final service = _groupService;
    if (service == null) return;
    final values = await _showGroupForm(
      joining: true,
      initialInvitation: initialInvitation,
    );
    if (values == null) return;
    if (values.any((value) => value.isEmpty)) {
      _showMessage(AppStrings.requiredFields);
      return;
    }

    final invitation = Uri.tryParse(values[0]);
    final token = invitation?.queryParameters['invite'] ?? values[0];
    if (token.isEmpty) {
      _showMessage(AppStrings.invalidInvitation);
      return;
    }
    try {
      final group = await service.joinGroup(token, values[1]);
      await _loadGroups();
      final meetingId = invitation?.queryParameters['meeting'];
      if (meetingId == null) {
        if (mounted) _openGroup(group);
        return;
      }
      final meeting = await service.getMeeting(group.id, meetingId);
      if (meeting == null) {
        if (mounted) _showMessage(AppStrings.meetingNotFound);
        return;
      }
      if (mounted) _openMeeting(group, meeting);
    } on Exception {
      if (mounted) _showMessage(AppStrings.backendActionFailed);
    }
  }

  void _openGroup(Group group) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GroupMeetingsScreen(group: group),
      ),
    );
  }

  void _openMeeting(Group group, Meeting meeting) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MeetingRoomScreen(group: group, meeting: meeting),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildGroupList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage case final message?) {
      return Center(child: Text(message));
    }
    if (_groups.isEmpty) return const Center(child: Text(AppStrings.noGroups));
    return RefreshIndicator(
      onRefresh: _loadGroups,
      child: ListView.builder(
        itemCount: _groups.length,
        itemBuilder: (context, index) {
          final group = _groups[index];
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.group_outlined)),
            title: Text(group.name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openGroup(group),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceAvailable = _groupService != null;
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.asset('assets/images/gathertogether_logo.png'),
          ),
        ),
        title: const Text(AppStrings.appTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.groupsTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(AppStrings.groupsInstructions),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: serviceAvailable ? _createGroup : null,
                    icon: const Icon(Icons.add),
                    label: const Text(AppStrings.createGroup),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: serviceAvailable ? _joinGroup : null,
                    icon: const Icon(Icons.link),
                    label: const Text(AppStrings.joinGroup),
                  ),
                ),
              ],
            ),
            if (!serviceAvailable)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  widget.initializationError ??
                      AppStrings.backendNotConfigured,
                ),
              ),
            const SizedBox(height: 12),
            Expanded(child: _buildGroupList()),
          ],
        ),
      ),
    );
  }
}
