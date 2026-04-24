import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_provider.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(notificationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Push Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showStepInfo(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Server-side status banner
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.construction),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Push notification delivery requires FCM credentials to be '
                      'configured on your AppMsgr server. See QUICKSTART.md § Push '
                      'for the setup steps.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Device Registration', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Register this device to receive push notifications from AppMsgr. '
            'The app will request permission and obtain an FCM token.',
          ),
          const SizedBox(height: 16),
          stateAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Error: $e', style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => ref.read(notificationProvider.notifier).register(),
                  child: const Text('Retry'),
                ),
              ],
            ),
            data: (state) => switch (state) {
              RegistrationState.idle => FilledButton.icon(
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('Register for push notifications'),
                  onPressed: () => ref.read(notificationProvider.notifier).register(),
                ),
              RegistrationState.registering => const Row(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(width: 12),
                    Text('Registering device...'),
                  ],
                ),
              RegistrationState.registered => const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Device registered! Push notifications are active.'),
                  ],
                ),
              RegistrationState.error => const Text('Registration failed — see above'),
            },
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          const Text('What AppMsgr sends push notifications for:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...[
            ('New direct message', Icons.chat),
            ('Alliance chat mention', Icons.group),
            ('Mail received', Icons.mail),
            ('System announcement', Icons.campaign),
          ].map((item) => ListTile(
                leading: Icon(item.$2),
                title: Text(item.$1),
                dense: true,
              )),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          const Text('Platform notes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          const Text(
            '• Android: Firebase Cloud Messaging (FCM)\n'
            '• iOS: Apple Push Notification service (APNs) — requires Apple Developer account\n'
            '• Server config: POST /api/v1/notifications/push-config with your Firebase credentials',
            style: TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _showStepInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Step 4: Push Notifications'),
        content: const Text(
          'This screen registers the device with AppMsgr. '
          'Before notifications can be delivered, configure FCM credentials '
          'on your AppMsgr server using the push-config endpoint.\n\n'
          'See QUICKSTART.md and TRANSLATION_PROVIDERS.md for provider details.',
        ),
        actions: [TextButton(onPressed: Navigator.of(context).pop, child: const Text('Got it'))],
      ),
    );
  }
}
