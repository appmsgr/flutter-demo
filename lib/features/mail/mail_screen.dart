import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config.dart';
import '../../providers/appmsgr_client.dart';
import '../../shared/widgets/error_view.dart';
import 'mail_provider.dart';
import 'widgets/mail_tile.dart';

class MailScreen extends ConsumerWidget {
  const MailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inboxAsync = ref.watch(mailInboxProvider);
    final unreadAsync = ref.watch(unreadCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Mail'),
            const SizedBox(width: 8),
            unreadAsync.maybeWhen(
              data: (n) => n > 0
                  ? Badge(label: Text('$n'), child: const SizedBox(width: 4))
                  : const SizedBox.shrink(),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Step 2: Mail inbox',
            onPressed: () => _showStepInfo(context),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            tooltip: 'Send demo mail',
            onPressed: () => _sendDemoMail(context, ref),
          ),
        ],
      ),
      body: inboxAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(mailInboxProvider)),
        data: (mails) {
          if (mails.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.mail_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No mail yet — tap ✉ to send a demo message'),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: mails.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final mail = mails[i];
              return MailTile(
                mail: mail,
                onTap: () async {
                  final client = ref.read(appMsgrClientProvider);
                  await client.mail.markAsRead(mailId: mail.id);
                  ref.invalidate(mailInboxProvider);
                  ref.invalidate(unreadCountProvider);
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _sendDemoMail(BuildContext context, WidgetRef ref) async {
    final client = ref.read(appMsgrClientProvider);
    await client.mail.sendMail(
      tenantId: AppMsgrDemoConfig.tenantId,
      recipientType: 'player',
      recipientId: 'demo-player',
      subject: 'Welcome to AppMsgr!',
      body: 'This is a demo mail sent from your Flutter app. '
          'Check out the mail documentation at docs.appmsgr.com.',
      type: 'system',
    );
    ref.invalidate(mailInboxProvider);
    ref.invalidate(unreadCountProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo mail sent!')),
      );
    }
  }

  void _showStepInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Step 2: Mail Inbox'),
        content: const Text(
          'Mail is persistent (not real-time). Use it for system messages, '
          'rewards, battle reports, and player-to-player messages.\n\n'
          'Tap ✉ in the toolbar to send yourself a demo mail. '
          'Tap a mail item to mark it as read.',
        ),
        actions: [TextButton(onPressed: Navigator.of(context).pop, child: const Text('Got it'))],
      ),
    );
  }
}
