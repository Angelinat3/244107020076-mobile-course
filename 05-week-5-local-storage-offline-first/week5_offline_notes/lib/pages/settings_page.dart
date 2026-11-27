import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notes_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkModeAsync = ref.watch(darkModeProvider);
    final forceOffline = ref.watch(forceOfflineProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          darkModeAsync.when(
            loading: () => const ListTile(
              title: Text('Dark Mode'),
              trailing: CircularProgressIndicator(),
            ),
            error: (err, _) => ListTile(
              title: const Text('Dark Mode'),
              subtitle: Text('Error: $err'),
            ),
            data: (isDark) => SwitchListTile(
              title: const Text('Dark Mode'),
              value: isDark,
              onChanged: (_) =>
                  ref.read(darkModeProvider.notifier).toggle(),
            ),
          ),
          SwitchListTile(
            title: const Text('Simulate Offline Mode'),
            subtitle: const Text('Skip background sync & network refresh'),
            value: forceOffline,
            onChanged: (val) =>
                ref.read(forceOfflineProvider.notifier).setOffline(val),
          ),
          FutureBuilder<String?>(
            future: ref.read(prefsRepositoryProvider).getLastOpened(),
            builder: (context, snap) => ListTile(
              title: const Text('Last Opened'),
              subtitle: Text(snap.data ?? 'Not recorded yet'),
            ),
          ),
        ],
      ),
    );
  }
}