import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'config.dart';
import 'features/setup/setup_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: AppMsgrDemoApp(),
    ),
  );
}

class AppMsgrDemoApp extends StatelessWidget {
  const AppMsgrDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppMsgrDemoConfig.isConfigured) {
      return MaterialApp(
        title: 'AppMsgr Demo',
        theme: _theme(),
        home: const SetupScreen(),
      );
    }
    return MaterialApp.router(
      title: 'AppMsgr Demo',
      theme: _theme(),
      routerConfig: appRouter,
    );
  }

  ThemeData _theme() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
        ),
      );
}
