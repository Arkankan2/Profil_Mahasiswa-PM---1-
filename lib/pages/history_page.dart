import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: Consumer<AccountState>(
        builder: (context, state, child) {
          final items = state.activities;
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada aktivitas'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) => ListTile(
              dense: true,
              leading: const Icon(Icons.history, size: 20),
              title: Text(items[index]),
            ),
          );
        },
      ),
    );
  }
}
