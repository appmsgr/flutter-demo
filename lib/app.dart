import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/chat/chat_screen.dart';
import 'features/mail/mail_screen.dart';
import 'features/notifications/notification_screen.dart';

final appRouter = GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const ChatScreen()),
        GoRoute(path: '/mail', builder: (_, __) => const MailScreen()),
        GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationScreen(),
        ),
      ],
    ),
  ],
);

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = switch (location) {
      '/mail' => 1,
      '/notifications' => 2,
      _ => 0,
    };

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go('/');
            case 1:
              context.go('/mail');
            case 2:
              context.go('/notifications');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.mail_outline), label: 'Mail'),
          NavigationDestination(icon: Icon(Icons.notifications_outlined), label: 'Push'),
        ],
      ),
    );
  }
}
