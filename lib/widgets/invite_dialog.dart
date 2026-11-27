import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../strings.dart';

/// Shows a QR code and copyable deep link for an invitation.
Future<void> showInviteDialog(BuildContext context, String inviteLink) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(AppStrings.inviteTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(AppStrings.inviteInstructions),
          const SizedBox(height: 12),
          QrImageView(data: inviteLink, size: 220),
          SelectableText(inviteLink),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: inviteLink));
            if (dialogContext.mounted) Navigator.pop(dialogContext);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppStrings.inviteLinkCopied)),
              );
            }
          },
          icon: const Icon(Icons.copy),
          label: const Text(AppStrings.copyInviteLink),
        ),
      ],
    ),
  );
}
