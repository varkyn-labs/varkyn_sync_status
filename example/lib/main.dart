import 'package:flutter/material.dart';
import 'package:varkyn_sync_status/varkyn_sync_status.dart';

void main() => runApp(const ExampleApp());

/// Shows all four states; follows the system light or dark theme.
class ExampleApp extends StatelessWidget {
  /// Creates the example app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'varkyn_sync_status',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Sync status banner')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SyncStatusBanner(state: SyncState.offline, pendingCount: 3),
            const SizedBox(height: 12),
            const SyncStatusBanner(state: SyncState.syncing, pendingCount: 2),
            const SizedBox(height: 12),
            SyncStatusBanner(
              state: SyncState.synced,
              lastSyncedAt: DateTime.now().subtract(
                const Duration(seconds: 10),
              ),
            ),
            const SizedBox(height: 12),
            // With onTap the error text adds " · Tap to retry"; what a tap does is up to the app.
            SyncStatusBanner(state: SyncState.error, onTap: () {}),
          ],
        ),
      ),
    );
  }
}
