import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/theme_state.dart';
import '../storage/database_helper.dart';
import '../storage/settings_storage.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _db = DatabaseHelper.instance;
  final _storage = SettingsStorage();

  int _cachedPosts = 0;
  int _pendingDrafts = 0;
  String? _savedEmail;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final posts = await _db.countCachedPosts();
    final drafts = await _db.countPendingDrafts();
    final email = await _storage.getLastEmail();
    if (!mounted) return;
    setState(() {
      _cachedPosts = posts;
      _pendingDrafts = drafts;
      _savedEmail = email;
    });
  }

  Future<void> _clearCache() async {
    await _db.clearCachedPosts();
    await _load();
  }

  Future<void> _forgetEmail() async {
    await _storage.clearLastEmail();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Consumer<ThemeState>(
            builder: (context, theme, child) => SwitchListTile(
              title: const Text('Mode Gelap'),
              subtitle: const Text('Nilai disimpan pada perangkat'),
              value: theme.isDark,
              onChanged: (value) =>
                  context.read<ThemeState>().setDark(value),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.storage),
            title: const Text('Cache Data Cloud'),
            subtitle: Text('$_cachedPosts post tersimpan'),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload),
            title: const Text('Draf menunggu sinkronisasi'),
            subtitle: Text('$_pendingDrafts draf'),
          ),
          ListTile(
            leading: const Icon(Icons.badge),
            title: const Text('Email terakhir'),
            subtitle: Text(_savedEmail ?? 'Belum tersimpan'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _clearCache,
            child: const Text('Hapus Cache Data Cloud'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _forgetEmail,
            child: const Text('Lupakan Email Tersimpan'),
          ),
        ],
      ),
    );
  }
}
