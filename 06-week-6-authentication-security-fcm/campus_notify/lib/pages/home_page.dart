import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../messaging/push_service.dart';
import '../providers/auth_provider.dart';
import '../routes.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _truncatedToken = 'Loading...';
  String _lastSyncLog = 'Not synced yet';
  bool _subscribed = true;

  @override
  void initState() {
    super.initState();
    _setupFcm();
  }

  Future<void> _setupFcm() async {
    final granted = await PushService.requestPermission();
    if (!granted) {
      if (mounted) {
        setState(() => _truncatedToken = 'Permission denied');
      }
      return;
    }

    await PushService.initFcmToken(
      onToken: (token) async {
        final preview =
            token.length > 12 ? '${token.substring(0, 12)}...' : token;
        if (mounted) {
          setState(() {
            _truncatedToken = preview;
            _lastSyncLog =
                'POST /devices synced at ${DateTime.now().toIso8601String()}';
          });
        }
      },
    );
  }

  Future<void> _toggleTopic(bool value) async {
    setState(() => _subscribed = value);
    if (value) {
      await FirebaseMessaging.instance.subscribeToTopic('campus-announcement');
    } else {
      await FirebaseMessaging.instance
          .unsubscribeFromTopic('campus-announcement');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notify'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.vpn_key),
              title: const Text('FCM Registration Token (Truncated)'),
              subtitle: Text('$_truncatedToken\n$_lastSyncLog'),
              isThreeLine: true,
            ),
          ),
          SwitchListTile(
            title: const Text('Topic: campus-announcement'),
            subtitle: const Text('Broadcast announcements for all students'),
            value: _subscribed,
            onChanged: _toggleTopic,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.campaign),
            label: const Text('Open Sample Announcement #3'),
            onPressed: () => context.push(AppRoutes.announcement('3')),
          ),
        ],
      ),
    );
  }
}