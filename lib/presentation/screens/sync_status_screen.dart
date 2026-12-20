import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/network/connectivity_helper.dart';
import '../../viewmodels/flashcard_viewmodel.dart';

// Diagnostics view for inspecting pending SQLite records, network reachability, and sync results.
class SyncStatusScreen extends StatefulWidget {
  final String? userId;
  final ConnectivityHelper? connectivityHelper;

  const SyncStatusScreen({
    super.key,
    this.userId,
    this.connectivityHelper,
  });

  @override
  State<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends State<SyncStatusScreen> {
  late final ConnectivityHelper _connectivity;
  bool? _isOnline;
  bool _checkingNetwork = false;

  @override
  void initState() {
    super.initState();
    _connectivity = widget.connectivityHelper ?? ConnectivityHelper();
    _refreshConnectivity();
  }

  Future<void> _refreshConnectivity() async {
    setState(() => _checkingNetwork = true);
    final online = await _connectivity.isOnline();
    if (!mounted) return;
    setState(() {
      _isOnline = online;
      _checkingNetwork = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlashcardViewModel>(
      builder: (context, vm, _) {
        final totalCards = vm.cards.length;
        final syncedCards = vm.cards.where((c) => c.isSynced == 1).length;
        final pendingCards = totalCards - syncedCards;
        final result = vm.lastSyncResult;

        final networkText = _checkingNetwork
            ? 'Checking...'
            : _isOnline == null
            ? 'Unknown'
            : _isOnline!
            ? 'Online'
            : 'Offline';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Sync Diagnostics'),
            actions: [
              IconButton(
                tooltip: 'Recheck Connection',
                icon: const Icon(Icons.refresh),
                onPressed: _checkingNetwork ? null : _refreshConnectivity,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: Icon(
                    _isOnline == true ? Icons.wifi : Icons.wifi_off,
                  ),
                  title: const Text('Network Status'),
                  subtitle: Text(networkText),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Local SQLite Cards'),
                      trailing: Text('$totalCards'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Synced with Cloud'),
                      trailing: Text('$syncedCards'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Pending Sync Queue'),
                      trailing: Text('$pendingCards'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.http),
                  title: const Text('Last Sync Status'),
                  subtitle: Text(
                    result == null
                        ? 'No sync run yet'
                        : 'HTTP ${result.statusCode} — ${result.message}',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: vm.isSyncing
                    ? null
                    : () async {
                  await vm.syncPending(userId: widget.userId);
                  await _refreshConnectivity();
                },
                icon: vm.isSyncing
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.cloud_upload_outlined),
                label: Text(vm.isSyncing ? 'Syncing...' : 'Sync Pending Cards'),
              ),
            ],
          ),
        );
      },
    );
  }
}
