// Screen 1: Hub + Sync status

// lib/ui/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/flashcard_viewmodel.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthViewModel auth = context.watch<AuthViewModel>();
    final FlashcardViewModel cardsVm = context.watch<FlashcardViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CodeTutor Hub'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthViewModel>().logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            'Hi, ${auth.userName.isEmpty ? "Learner" : auth.userName}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardsVm.isOnline ? Colors.teal.shade50 : Colors.amber.shade50,
            child: ListTile(
              leading: Icon(cardsVm.isOnline ? Icons.cloud_done : Icons.cloud_off),
              title: Text(cardsVm.isOnline ? 'Online Mode' : 'Offline Mode (SQLite)'),
              subtitle: Text(cardsVm.statusBanner),
              trailing: FilledButton.tonal(
                onPressed: cardsVm.isLoading
                    ? null
                    : () => context.read<FlashcardViewModel>().syncAllNow(),
                child: const Text('Sync'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(child: _StatTile(label: 'Cards', value: '${cardsVm.totalCount}')),
              const SizedBox(width: 10),
              Expanded(child: _StatTile(label: 'Mastered', value: '${cardsVm.masteredCount}')),
              const SizedBox(width: 10),
              Expanded(child: _StatTile(label: 'Pending', value: '${cardsVm.unsyncedCount}')),
            ],
          ),
          const SizedBox(height: 20),
          const Text('HTTP Status Check (100 / 200 / 400 / 500)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final int code in <int>[100, 200, 400, 500])
                OutlinedButton(
                  onPressed: () => context.read<FlashcardViewModel>().testHttpStatusCode(code),
                  child: Text('$code'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
