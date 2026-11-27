import 'package:material_ui/material_ui.dart';

import '../strings.dart';

/// Values collected by the meeting creation form.
class MeetingFormData {
  /// Creates meeting form data.
  const MeetingFormData({
    required this.name,
    required this.mode,
    required this.time,
  });

  /// Meeting name.
  final String name;

  /// Meeting travel mode.
  final String mode;

  /// Selected local date and time.
  final DateTime time;
}

/// Collects a meeting name, time, and departure or arrival mode.
class CreateMeetingDialog extends StatefulWidget {
  /// Creates the meeting form dialog.
  const CreateMeetingDialog({super.key});

  /// Opens the dialog and returns its values when the form is valid.
  static Future<MeetingFormData?> show(BuildContext context) {
    return showDialog<MeetingFormData>(
      context: context,
      builder: (_) => const CreateMeetingDialog(),
    );
  }

  @override
  State<CreateMeetingDialog> createState() => _CreateMeetingDialogState();
}

class _CreateMeetingDialogState extends State<CreateMeetingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime _time = DateTime.now().add(const Duration(hours: 1));
  String _mode = 'departure';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _time,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (time == null) return;
    setState(
      () => _time = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      MeetingFormData(
        name: _nameController.text.trim(),
        mode: _mode,
        time: _time,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime =
        '${MaterialLocalizations.of(context).formatFullDate(_time)} '
        '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_time))}';
    return AlertDialog(
      title: const Text(AppStrings.createMeeting),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: AppStrings.meetingName),
              validator: (value) => value == null || value.trim().isEmpty
                  ? AppStrings.requiredFields
                  : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _mode,
              decoration: const InputDecoration(labelText: AppStrings.meetingMode),
              items: [
                DropdownMenuItem(
                  value: 'departure',
                  child: Text(AppStrings.departureMode),
                ),
                DropdownMenuItem(
                  value: 'arrival',
                  child: Text(AppStrings.arrivalMode),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _mode = value);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppStrings.meetingTime),
              subtitle: Text(formattedTime),
              trailing: const Icon(Icons.calendar_month),
              onTap: _selectTime,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(AppStrings.createMeeting),
        ),
      ],
    );
  }
}
