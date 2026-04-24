import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

class MailTile extends StatelessWidget {
  const MailTile({super.key, required this.mail, required this.onTap});

  final Mail mail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isRead = mail.isRead ?? false;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isRead ? colors.surfaceContainerHighest : colors.primaryContainer,
        child: Icon(
          Icons.mail_outline,
          color: isRead ? colors.onSurfaceVariant : colors.primary,
        ),
      ),
      title: Text(
        mail.subject ?? '(No subject)',
        style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold),
      ),
      subtitle: Text(
        mail.body ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        timeago.format(mail.createdAt),
        style: const TextStyle(fontSize: 11),
      ),
      onTap: onTap,
    );
  }
}
