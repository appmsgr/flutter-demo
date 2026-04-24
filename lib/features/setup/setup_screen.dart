import 'package:flutter/material.dart';

/// Shown when APPMSGR_API_KEY or APPMSGR_TENANT_ID are not set via --dart-define.
class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.settings_ethernet, size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 24),
              Text('Configure AppMsgr', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              const Text(
                'Run the app with your API key and Tenant ID:',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const SelectableText(
                  'flutter run \\\n'
                  '  --dart-define=APPMSGR_API_KEY=appmsgr_live_xxx \\\n'
                  '  --dart-define=APPMSGR_TENANT_ID=your-tenant-uuid',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Or use the VS Code launch config or ./scripts/run_demo.sh',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 24),
              FilledButton.tonal(
                onPressed: () {
                  // Docs URL — update once dashboard is live
                },
                child: const Text('Get a free API key at appmsgr.com'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
